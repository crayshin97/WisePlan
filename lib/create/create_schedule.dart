import 'package:flutter/material.dart';
import 'package:wiseplan/common_function.dart';
import 'package:wiseplan/create/repeat.dart';


class CreateSchedulePage extends StatefulWidget{
  @override
  State<CreateSchedulePage> createState() => _CreateSchedulePage();
}

class _CreateSchedulePage extends State<CreateSchedulePage>{
  final _formKey = GlobalKey<FormState>();  // 提交表單用
  final TextEditingController _nameController = TextEditingController();  // 行程名稱
  final TextEditingController _addressController = TextEditingController();  // 位置
  final TextEditingController _remarkController = TextEditingController();   // 備註
  final Color eventColor = Colors.green;  // 行程顏色
  late DateTime _startTime, _endTime;   // 開始跟結束的時間
  bool allDay = false;

  @override
  void initState(){  // 初始化時間
    super.initState();
    _startTime = _getStartTime();
    _endTime = _startTime.add(const Duration(hours: 1));
  }

  static DateTime _getStartTime(){  // 取得開始時間，預設為進入頁面的時間點+1小的整點
    DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour+1);
  }

  void _showRepeatPage() async{
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RepeatPage(eventColor: eventColor, nowTime: _startTime))
    );
  }

  void _submitForm(){
    // 提交建立行程
    if(_formKey.currentState?.validate() ?? false){
      _formKey.currentState?.save();
      print("Name ${_nameController.text}");
      print("startTime: $_startTime");
      print("endTime: $_endTime");

      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    DateTime nowDateTime = isStartDate ? _startTime : _endTime;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: nowDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(MaxYear),
    );
    if (picked != null) {
      DateTime newDateTime = DateTime(picked.year, picked.month, picked.day, nowDateTime.hour, nowDateTime.minute);
      setState(() {
        if (isStartDate) {
          _startTime = newDateTime;
          if (_startTime.isAfter(_endTime)) {
            _endTime = _startTime.add(const Duration(hours: 1)); // 确保结束时间比开始时间晚
          }
        } else {
          _endTime = newDateTime;
          if (_endTime.isBefore(_startTime)) {
            _startTime = _endTime.subtract(const Duration(hours: 1)); // 确保开始时间比结束时间早
          }
        }
      });
    }
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    TimeOfDay nowTime = isStartTime
        ? TimeOfDay.fromDateTime(_startTime)
        : TimeOfDay.fromDateTime(_endTime);
    DateTime nowDate = isStartTime ? _startTime : _endTime;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: nowTime,
    );
    if (picked != null) {
      DateTime newDateTime = DateTime(nowDate.year, nowDate.month, nowDate.day, picked.hour, picked.minute);
      setState(() {
        if (isStartTime) {
          _startTime = newDateTime;
          if (_startTime.isAfter(_endTime)) {
            _endTime = _startTime.add(const Duration(hours: 1)); // 确保结束时间比开始时间晚
          }
        } else {
          _endTime = newDateTime;
          if (_endTime.isBefore(_startTime)) {
            _startTime = _endTime.subtract(const Duration(hours: 1)); // 确保开始时间比结束时间早
          }
        }
      });
    }
  }



  Widget _buildDateTime(bool isStart){
    DateTime time = isStart ? _startTime : _endTime;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => _selectDate(context, isStart),
            child: Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0)
                ),
                child: systemText(text: formatDateTime(time: time, allFalse: true), size: 4.0)
            ),
          ),

          if(!allDay)
            GestureDetector(
              onTap: () => _selectTime(context, isStart),
              child: Container(
                  padding: EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0)
                  ),
                  child: systemText(text: formatDateTime(time: time, onlyTime: true), size: 4.0)
              ),
            ),
            // Container(child: systemText(text: formatDateTime(time: time, onlyTime: true), size: 4.0))
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context){
    const double componentHeight = 50.0;  // 每個選項的高度

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(  // 返回上一頁
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => _submitForm(),
            child: Text(
                "儲存",
                style: TextStyle(fontSize: 20, color: eventColor)
            ),
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: "標題",
                  hintStyle: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                style: TextStyle(fontSize: 30),
                validator: (value){
                  if(value == null || value.isEmpty)
                    return "尚未輸入標題";
                  return null;
                }
              ),

              Column(
                children: [
                  buildSwitchListTile(
                    title: systemText(text: "整天"),
                    value: allDay,
                    switchScale: 0.75,
                    onChange: (value) => setState(() => allDay=value),
                    icon: Icons.access_time,
                    color: eventColor,
                  ),
                  Row(
                    children: [
                      _buildDateTime(true),
                      Container(
                        width: 40,
                        child: Icon(Icons.arrow_forward),
                      ),
                      _buildDateTime(false),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),
              Divider(),

              buildTextField(
                controller: _addressController,
                icon: Icons.location_on,
                color: eventColor,
                hintText: "位置",
                componentHeight: componentHeight,
              ),
              // Divider(),

              buildTextField(
                controller: _remarkController,
                icon: Icons.note,
                color: eventColor,
                hintText: "備註",
                componentHeight: componentHeight,
              ),
              // Divider(),

              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showRepeatPage(),
                  child: Container(
                    height: componentHeight,
                    width: double.infinity,
                    child: Row(
                      children: [
                        Icon(Icons.repeat, color: eventColor),
                        SizedBox(width: 8),
                        systemText(text: "重複")
                      ],
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),

    );
  }
}

Widget _buildGridView({
  required int start,
  required int timeLength,
  required int selectType,
  required Function(int) onChange,
}) {
  return Container(
    height: 120,
    child: ListWheelScrollView(
      itemExtent: 40,
      diameterRatio: 2.5,
      physics: FixedExtentScrollPhysics(),
      onSelectedItemChanged: (newValue) {
        onChange(newValue + start);
      },
      controller: FixedExtentScrollController(initialItem: selectType - start),
      children: List.generate(timeLength, (value) {
        return Center(
          child: Container(
            height: 40,
            color: value + start == selectType ? Colors.blue.withOpacity(0.3) : null,
            child: Center(
              child: Text('${start + value}'),
            ),
          ),
        );
      }),
    ),
  );
}

int getDaysInMonth(int year, int month) {
  // 某年某月有幾天
  return DateTime(year, month + 1, 0).day;
}