import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/material.dart';

enum EventType {singleDay, allDay, multiDay, multiDayAllDay}
abstract class DataConvertible{
  Map<String, dynamic> toMap() => throw UnimplementedError();
  static DataConvertible fromMap(Map<String, dynamic> map) => throw UnimplementedError();
}

class Schedule implements DataConvertible{
  /*
  id:        行程編號
  name:      行程名稱
  remarks:   備註
  startTime: 開始時間
  endTime:   結束時間
  color:     行程顏色
  eventType: 事件類型(單日、整天、跨日)
   */
  int? id;
  String name, remarks;
  String startTime, endTime;
  String color;
  EventType eventType;

  Schedule({  // 建構函數
    this.id,
    required this.name,
    this.remarks = "",
    String? startTime, String? endTime,
    required this.color,
    required this.eventType,
  }):
      startTime = startTime ?? DateTime.now().toIso8601String(),
      endTime = endTime ?? DateTime.now().add(const Duration(hours: 1)).toIso8601String();

  @override
  Map<String, dynamic> toMap(){
    // 映射成map
    return {
      'id': id,
      'name': name,
      'remarks': remarks,
      'startTime': startTime, 'endTime': endTime,
      'color': color,
      'eventType': eventType.index,
    };
  }

  static Schedule fromMap(Map<String, dynamic> map){
    return Schedule(
      id: map['id'],
      name: map['name'],
      remarks: map['remarks'],
      startTime: map['startTime'], endTime: map['endTime'],
      color: map['color'],
      eventType: EventType.values[map['eventType']],
    );
  }

  DateTime get startDateTime => DateTime.parse(startTime);
  DateTime get endDateTime => DateTime.parse(endTime);
  Color get eventColor => Color(int.parse('0xff$color'));

  @override
  String toString(){
    return "Schedule{id: $id, "
        "name: $name, "
        "remarks: $remarks, "
        "startTime: ${DateTime.parse(startTime)}, "
        "endTime: ${DateTime.parse(endTime)}, "
        "color: $color,"
        "eventType: $eventType}";
  }
}

class Person implements DataConvertible{
  /*
  id:                會員編號
  name:              會員名稱
  account:           帳號
  password:          密碼
  birthday:          生日
  registrationTime:  註冊日期
   */
  int? id;
  String name;
  String account, password;
  String? birthday;
  String registrationTime;

  Person({
    this.id,
    required this.name,
    required this.account, required this.password,
    this.birthday,
    String? registrationTime,
  }):
        registrationTime = DateTime.now().toIso8601String();

  @override
  Map<String, dynamic> toMap(){
    return {
      'id': id,
      'name': name,
      'account': account, 'password': password,
      'birthday': birthday,
      'registrationTime': registrationTime,
    };
  }

  static Person fromMap(Map<String, dynamic> map){
    return Person(
      id: map['id'],
      name: map['name'],
      account: map['account'], password: map['password'],
      birthday: map['birthday'],
      registrationTime: map['registrationTime'],
    );
  }

  @override
  String toString(){
    return "Person{"
        "id: $id,"
        "name: $name,"
        "account: $account, password: $password,"
        "birthday: $birthday,"
        "registrationTime: ${DateTime.parse(registrationTime)}";
  }
}


abstract class BaseDatabase{
  /*
  資料庫基本結構
   */
  static Database? _database;

  String get tableName;  // 子類別名稱

  Future<Database> get database async{
    // 讀取資料庫
    if(_database != null) {
      await _checkDBTableExists(_database!);  // 確認資料表有沒有存在
      return _database!;
    }
    _database = await _initDB();  // 不存在，建立一個新的資料庫
    return _database!;
  }

  Future<Database> _initDB() async{
    // 初始化資料庫
    String path = join(await getDatabasesPath(), "calendar.db");
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }
  Future<void> _checkDBTableExists(Database db) async{
    // 確認資料表有沒有存在
    List<Map<String, dynamic>> tables = await db.rawQuery( // 讀取資料庫裡面的資料表名稱
      '''
      SELECT name
      FROM sqlite_master
      WHERE name='$tableName'
      '''
    );
    if(tables.isEmpty){  // 空的，表示資料表不存在
      await _createDB(db, 1);  // 建立新的資料表
    }
  }
  Future<void> _createDB(Database db, int version) {
    // 建立資料表，由子類別 override
    throw UnimplementedError('_createDB 沒有被 $tableName override');
  }

  Future<int> insert(DataConvertible data) async{
    // 插入資料
    final Database db = await database;
    return db.insert(tableName, data.toMap());
  }
  Future<int> delete(int id) async{
    // 刪除資料
    final Database db = await database;
    return db.delete(tableName, where: 'id=?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getTableContents(String tableName) async{
    // 查詢資料
    final Database db = await database;
    return db.query(tableName);
  }
}

class ScheduleDatabase extends BaseDatabase{
  @override
  String get tableName => 'Schedule';
  
  @override
  Future<void> _createDB(Database db, int version) async{
    // 建立資料表
    await db.execute(
      '''
      CREATE TABLE Schedule(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        remarks TEXT,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        color TEXT NOT NULL,
        eventType INTEGER NOT NULL
      )
      '''
    );
  }

  Future<int> update(Schedule schedule) async{
    // 更新資料
    final Database db = await database;
    return db.update(
        tableName,
        schedule.toMap(),
        where: 'id = ?',
        whereArgs: [schedule.id]
    );
  }

  Future<List<Schedule>> getAllSchedule() async{
    // 取得資料表內的所有行程
    final List<Map<String, dynamic>> maps = await super.getTableContents(tableName);
    List<Schedule> schedules = List.generate(maps.length, (i) {
      return Schedule.fromMap(maps[i]);
    });

    // 添加日志记录以验证数据
    for (var schedule in schedules) {
      print("Loaded schedule: $schedule");
    }

    return schedules;
  }

  Future<void> deleteAllSchedules() async {
    // 刪除資料表中的所有行程
    final List<Schedule> schedules = await getAllSchedule();
    for (var schedule in schedules) {
      if (schedule.id != null) {
        await super.delete(schedule.id!);
      }
    }
  }
}

class PersonDatabase extends BaseDatabase{
  @override
  String get tableName => "Person";

  @override
  Future<void> _createDB(Database db, int version) async{
    // 建立資料表
    await db.execute(
      '''
      CREATE TABLE Person(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        account TEXT NOT NULL,
        password TEXT NOT NULL,
        birthday TEXT,
        registrationTime TEXT NOT NULL
      )
      '''
    );
  }

  Future<List<Person>> getAllPerson() async{
    // 取得所有人的資料
    final List<Map<String, dynamic>> maps = await super.getTableContents(tableName);
    return List.generate(maps.length, (i) => Person.fromMap(maps[i]));
  }
}