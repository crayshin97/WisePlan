// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:wiseplan/data.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // 引入 sqflite_common_ffi 库
// 引入 sqflite_common 库

void main() async{
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('ScheduleDatabase', (){
    late ScheduleDatabase scheduleDB;
    late PersonDatabase personDB;

    setUp(() {
      scheduleDB = ScheduleDatabase();
      personDB = PersonDatabase();
    });

    test('Insert and delete schedule', () async{
      Schedule schedule = Schedule(name: "五安", remarks: "123", color: '', eventType: EventType.singleDay);
      await scheduleDB.insert(schedule);

      List<DataConvertible> schedules = await scheduleDB.getAllSchedule();
      for (var schedule in schedules) {
        print(schedule);
      }

      await scheduleDB.delete(1);
      schedules = await scheduleDB.getAllSchedule();
      print("after delete");
      for (var schedule in schedules) {
        print(schedule);
      }
      print("");

      Person person = Person(name: "早安", account: "person1", password: "123");
      await personDB.insert(person);

      List<Person> persons = await personDB.getAllPerson();
      for (var person in persons) {
        print(person);
      }

      await personDB.delete(1);
      persons = await personDB.getAllPerson();
      print("after delete");
      for (var person in persons) {
        print(person);
      }

    });
  });

}