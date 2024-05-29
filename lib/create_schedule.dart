import 'package:flutter/material.dart';
import 'package:wiseplan/shake.dart';
import 'package:wiseplan/common_function.dart';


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
      MaterialPageRoute(builder: (context) => RepeatPage(eventColor: eventColor))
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

class RepeatPage extends StatefulWidget {
  final Color eventColor;  // 行程顏色

  RepeatPage({required this.eventColor});

  @override
  _RepeatPageState createState() => _RepeatPageState();
}

class _RepeatPageState extends State<RepeatPage> {
  String _selectedMode = "不重複";    // 重複模式
  String _selectedDuration = "永遠";  // 重複次數
  // 分別為每種模式設置控制器
  final List<TextEditingController> _repeatTimeController = List.generate(4, (index) => TextEditingController(text: "1"));
  static const List<String> _modes = ["天", "周", "個月", "年"];  // 重複文字
  static const List<int> _modeUpLimit = [999, 99, 99, 10];      // 重複上限
  // 周重複
  List<String> _selectedWeekDays = [];
  // 月重複
  String _selectedMonthMode = "在第1號重複";
  List<int> _selectedMonthDays = [];
  // 年重複
  String _selectedYearMode = "在6月1號重複";
  List<int> _selectedYearMonths = [];

  @override
  void initState() => super.initState();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('重複'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              print(_selectedDuration);
              print(_selectedMode);
            },
            child: const Text("儲存", style: TextStyle(fontSize: 20)),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildRepeatModeSection(),
            if (_selectedMode != "不重複") _buildRepeatDurationSection(),  // 非不重複才能修改次數
          ],
        ),
      ),
    );
  }

  Widget _buildRepeatModeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '選擇重複模式',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Column(
          children: [
            buildCategory(  // 用card包住
              settings: [
                _buildListTile(  // 不重複
                    duration: "不重複",
                    selectedType: _selectedMode,
                    onSelected: (value) => setState(() => _selectedMode = value)
                ),
                // 放入其他重複模式
                ...List.generate(_modes.length, (index) {
                  String mode = _modes[index];
                  return Column(
                    children: [
                      _buildModeTileWithInput(mode, index, _modeUpLimit[index]),
                      if(_selectedMode == mode) _buildModeDetailSelector(mode),  // 選擇指定模式才會有更多細節彈出
                    ],
                  );
                }),
              ]
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRepeatDurationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16),
        Text(
          '選擇重複時長',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        Column(
          children: [
            _buildListTile(
                duration: "永遠",
                selectedType: _selectedDuration,
                onSelected: (value) => setState(() => _selectedDuration = value)
            ),
            _buildListTile(
                duration: "具體重複次數",
                selectedType: _selectedDuration,
                onSelected: (value) => setState(() => _selectedDuration = value)
            ),
            _buildListTile(
              duration: "至",
              selectedType: _selectedDuration,
              onSelected: (value) => setState(() => _selectedDuration = value)
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListTile({  // 實踐ListTile的內容
    required String duration,
    required String selectedType,
    required ValueChanged<String> onSelected
  }) {
    return ListTile(
      title: Text(duration),
      leading: Radio<String>(
        value: duration,
        groupValue: selectedType,
        onChanged: (String? value) => onSelected(value!),
      ),
      onTap: () => onSelected(duration),
    );
  }

  void _modeChange(String mode){
    // 切換模式時，將原本模式的值設為1
    setState(() {
      if(_selectedMode != mode){  // 切換重複模式
        int index = _modes.indexOf(_selectedMode);
        if(0 <= index && index <_repeatTimeController.length) {  // 不重複不需要設定為1
          _repeatTimeController[index].text = "1";
        }
      }
      _selectedMode = mode;
    });
  }

  Widget _buildModeTileWithInput(String mode, int index, int upLimit) {
    TextEditingController controller = _repeatTimeController[index];  // 取得指定控制器

    return ListTile(
      title: Row(
        children: [
          Text("每"),
          Container(
            width: 30,
            margin: EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8.0),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                ),
              ),
              keyboardType: TextInputType.number,
              onTap: () => _modeChange(mode),
              onChanged: (value) {
                // 判定輸入的值是否有超出範圍
                int intValue = int.tryParse(value) ?? 1;
                if (intValue < 1) {
                  controller.text = "1";
                } else if (intValue > upLimit) {
                  controller.text = upLimit.toString();
                }
                // 移動光標到文本框的末尾
                controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));
              },
            ),
          ),
          Text(mode),
        ],
      ),
      leading: Radio<String>(
        value: mode,
        groupValue: _selectedMode,
        onChanged: (String? value) => _modeChange(value!),
      ),
      onTap: () => _modeChange(mode),
    );
  }

  Widget _buildWeekDaysSelector() {
    return Container(
      padding: EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (index) {  // 一周7天
          String day = weekMap[index+1]!;
          bool isSelected = _selectedWeekDays.contains(day);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedWeekDays.remove(day);
                } else {
                  _selectedWeekDays.add(day);
                }
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: isSelected ? widget.eventColor : Colors.transparent,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: systemText(text: day, size: -2.0),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildModeDetailSelector(String mode) {
    switch (mode) {
      case '周':
        return _buildWeekDaysSelector();
      // case '個月':
      //   return _buildMonthModeSelector();
      // case '年':
      //   return _buildYearModeSelector();
      default:
        return Container();
    }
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