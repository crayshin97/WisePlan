import 'package:flutter/material.dart';
import 'package:wiseplan/shake.dart';
import 'package:wiseplan/common_function.dart';
import 'package:wiseplan/create/repeat.dart';


class CreateSchedulePage extends StatefulWidget{
  @override
  State<CreateSchedulePage> createState() => _CreateSchedulePage();
}

class _CreateSchedulePage extends State<CreateSchedulePage>{
  final _formKey = GlobalKey<FormState>();  // 提交表單用
  final _shakeKey = GlobalKey<ShakeWidgetState>();  // 震動用
  final TextEditingController _nameController = TextEditingController();  // 行程名稱
  final TextEditingController _addressController = TextEditingController();  // 位置
  final TextEditingController _remarkController = TextEditingController();   // 備註
  final Color eventColor = Colors.green;  // 行程顏色
  late DateTime _startTime, _endTime;   // 開始跟結束的時間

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

  Future<void> _selectDateTime(BuildContext context, bool isStart) async {
    // 修改時間小頁面
    DateTime selectedTime = isStart ? _startTime : _endTime;

    await showDialog( // 建立一個小頁面
      context: context,
      barrierDismissible: false,  // 避免按到頁面以外的區域，關閉頁面
      builder: (BuildContext context) {
        return StatefulBuilder(  // 可以更改狀態
          builder: (context, setState) {
            void updateDateTime({int? year, int? month, int? day, int? hour, int? minute}) {
              // 更新選擇時間
              setState(() {
                selectedTime = DateTime(
                  year ?? selectedTime.year,
                  month ?? selectedTime.month,
                  day ?? selectedTime.day,
                  hour ?? selectedTime.hour,
                  minute ?? selectedTime.minute,
                );
              });
            }

            final List<Map<String, dynamic>> dataTimeParams = [  // 定義時間參數
              {"start": 2000, "value": selectedTime.year,   "onChange": (value) => updateDateTime(year: value),  "timeLength": 40},   // 年
              {"start": 1,    "value": selectedTime.month,  "onChange": (value) => updateDateTime(month: value), "timeLength": 12},   // 月
              {"start": 1,    "value": selectedTime.day,    "onChange": (value) => updateDateTime(day: value),  // 日
                "timeLength": getDaysInMonth(selectedTime.year, selectedTime.month)},  // 根據月份的不同會有不同的天數
              {"start": 0,    "value": selectedTime.hour,   "onChange": (value) => updateDateTime(hour: value),   "timeLength": 24},  // 小時
              {"start": 0,    "value": selectedTime.minute, "onChange": (value) => updateDateTime(minute: value), "timeLength": 60},  // 分鐘
            ];
            List<Widget> buildDateTimeGrids(){
              // 生成內容
              return dataTimeParams.map((param){
                return Expanded(
                  child: _buildGridView(
                    start: param["start"],
                    timeLength: param["timeLength"],
                    selectType: param["value"],
                    onChange: param["onChange"],
                  )
                );
              }).toList();
            }

            return Dialog(
              child: SingleChildScrollView(  // 允許畫面滾動
                child: ShakeWidget(  // 建立震動物件
                  key: _shakeKey,
                  duration: const Duration(milliseconds: 500),
                  child:  Container(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(  // 標題，顯示目前選擇的時間
                          formatDateTime(selectedTime),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16.0), // 間格

                        Row(  // 用來修改時間
                          children: buildDateTimeGrids(),  // 放入時間
                        ),

                        Row(
                          children: [
                            Expanded(  // 取消
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("取消", textAlign: TextAlign.center),
                              ),
                            ),
                            Expanded(  // 確認
                              child: ElevatedButton(
                                onPressed: () {
                                  if (isStart) {  // 開始時間
                                    if (selectedTime.isAfter(_endTime)) {
                                      _shakeKey.currentState?.shake();  // 震動
                                      showErrorDialog(context, '開始時間不能晚於結束時間');
                                      return;
                                    }
                                    setState(() => _startTime = selectedTime);
                                  } else {  // 結束時間
                                    if (selectedTime.isBefore(_startTime)) {
                                      _shakeKey.currentState?.shake();  // 震動
                                      showErrorDialog(context, '結束時間不能早於開始時間');
                                      return;
                                    }
                                    setState(() => _endTime = selectedTime);
                                  }
                                  Navigator.of(context).pop();  // 離開修改頁面
                                },
                                child: const Text('確認', textAlign: TextAlign.center),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    setState(() {});   // 更新建立頁面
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
              ElevatedButton(
                onPressed: () => _selectDateTime(context, true),
                child: Text(
                  formatDateTime(_startTime)
                ),
              ),

              ElevatedButton(
                onPressed: () => _selectDateTime(context, false),
                child: Text(
                    formatDateTime(_endTime)
                ),
              ),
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