import 'package:flutter/material.dart';
import 'package:wiseplan/common_function.dart';
import 'package:wiseplan/create/repeat.dart';
import 'package:wiseplan/data.dart';
import 'package:intl/intl.dart';


class CreateSchedulePage extends StatefulWidget{
  final Schedule? schedule;

  const CreateSchedulePage({super.key, this.schedule});

  @override
  State<CreateSchedulePage> createState() => _CreateSchedulePage();
}

class _CreateSchedulePage extends State<CreateSchedulePage>{
  final _formKey = GlobalKey<FormState>();  // 提交表單用
  final TextEditingController _nameController = TextEditingController();  // 行程名稱
  final TextEditingController _addressController = TextEditingController();  // 位置
  final TextEditingController _remarkController = TextEditingController();   // 備註
  late Color eventColor;  // 行程顏色
  late DateTime _startTime, _endTime;   // 開始跟結束的時間
  late bool allDay;

  @override
  void initState(){  // 初始化時間
    super.initState();
    if(widget.schedule != null){
      _nameController.text = widget.schedule!.name;
      _remarkController.text = widget.schedule!.remarks;
      _startTime = widget.schedule!.startDateTime;
      _endTime = widget.schedule!.endDateTime;
      eventColor = widget.schedule!.eventColor;
      if(widget.schedule!.eventType == EventType.allDay ||
         widget.schedule!.eventType == EventType.multiDayAllDay){
        allDay = true;
      } else{
        allDay = false;
      }
    }
    else{
      _startTime = _getStartTime();
      _endTime = _startTime.add(const Duration(hours: 1));
      eventColor = const Color(0xFF4CAF50);  // 綠色
      allDay = false;
    }
  }

  static DateTime _getStartTime(){  // 取得開始時間，預設為進入頁面的時間點+1小的整點
    DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour+1);
  }

  void showRepeatPage() async{//_showRepeatPage改成showRepeatPage
    await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => RepeatPage(eventColor: eventColor, nowTime: _startTime))
    );
  }

  void _submitForm() async {
    // 提交建立行程
    if(_formKey.currentState?.validate() ?? false){
      _formKey.currentState?.save();

      EventType eventType;
      if(isSameDay(_startTime, _endTime)){
        if(allDay){
          eventType = EventType.allDay;
        } else{
          eventType = EventType.singleDay;
        }
      } else{
        if(allDay){
          eventType = EventType.multiDayAllDay;
        } else{
          eventType = EventType.multiDay;
        }
      }

      Schedule schedule = Schedule(
        id: widget.schedule?.id,
        name: _nameController.text,
        remarks: _remarkController.text,
        startTime: _startTime.toIso8601String(),
        endTime: _endTime.toIso8601String(),
        color: eventColor.value.toRadixString(16),
        eventType: eventType,
      );

      ScheduleDatabase db = ScheduleDatabase();
      if(widget.schedule != null){
        await db.update(schedule);
        print('update successful');
      } else {
        await db.insert(schedule);
        print("save successful");
      }
      Navigator.pop(context, true);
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

  Widget _buildColorPicker() {
    return DropdownButtonFormField<Color>(
      value: eventColor,
      decoration: InputDecoration(
        labelText: '選擇顏色',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
      onChanged: (Color? newValue) {
        setState(() {
          eventColor = newValue!;
        });
      },
      items: colorOption.map<DropdownMenuItem<Color>>((Color color) {
        return DropdownMenuItem<Color>(
          value: color,
          child: Container(
            width: 24,
            height: 24,
            color: color,
          ),
        );
      }).toList(),
    );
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
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0)
                ),
                child: systemText(text: DateFormat("M月d日").format(time), size: 4.0)
            ),
          ),

          if(!allDay)
            GestureDetector(
              onTap: () => _selectTime(context, isStart),
              child: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0)
                  ),
                  child: systemText(text: DateFormat("HH:mm").format(time), size: 4.0)
              ),
            ),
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
                decoration: const InputDecoration(
                  hintText: "標題",
                  hintStyle: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                style: const TextStyle(fontSize: 30),
                validator: (value){
                  if(value == null || value.isEmpty) {
                    return "尚未輸入標題";
                  }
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
                      const SizedBox(
                        width: 40,
                        child: Icon(Icons.arrow_forward),
                      ),
                      _buildDateTime(false),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),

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

              // Material(
              //   color: Colors.transparent,
              //   child: InkWell(
              //     onTap: () => _showRepeatPage(),
              //     child: Container(
              //       height: componentHeight,
              //       width: double.infinity,
              //       child: Row(
              //         children: [
              //           Icon(Icons.repeat, color: eventColor),
              //           SizedBox(width: 8),
              //           systemText(text: "重複")
              //         ],
              //       ),
              //     ),
              //   ),
              // ),

              _buildColorPicker(),
            ],
          ),
        ),
      ),

    );
  }
}