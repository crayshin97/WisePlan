import 'package:flutter/material.dart';
import 'package:wiseplan/common_function.dart';

class RepeatPage extends StatefulWidget {
  final Color eventColor;  // 行程顏色
  final DateTime nowTime;  // 開始時間

  const RepeatPage({super.key, required this.eventColor, required this.nowTime});

  @override
  _RepeatPageState createState() => _RepeatPageState();
}

class _RepeatPageState extends State<RepeatPage> {
  String _selectedMode = "不重複";    // 重複模式
  String _repeatTitle = "此活動不會重複";  // 重複標題
  // 分別為每種模式設置控制器
  final List<TextEditingController> _repeatTimeController = List.generate(4, (index) => TextEditingController(text: "1"));
  static const List<String> MODES = ["天", "周", "個月", "年"];  // 重複文字
  static const List<int> MODUPLIMIT = [999, 99, 99, 10];      // 重複上限
  // 周重複
  final List<bool> _selectedWeekDays = List.generate(7, (weekday) => false);
  // 月重複
  final List<bool> _selectedMonthDays = List.generate(31, (day) => false);
  static const List<String> MONTHMODE = ["day", "week", "month"];
  late Map<String, String> monthModes;
  String _selectedMonthMode = MONTHMODE[0];
  // 年重複
  final List<bool> _selectedYearMonths = List.generate(12, (month) => false);
  static const List<String> YEARMODE = ["day", "month", "year"];
  late Map<String, String> yearModes;
  String _selectedYearMode = YEARMODE[0];
  // 重複次數模式
  String _selectedDuration = "永遠";
  final TextEditingController _repeatTimes = TextEditingController(text: "10");
  late DateTime _selectedEndDate;

  void _updateRepeatTitle(){
    String text = "此活動不會重複";
    int repeatNum = MODES.indexOf(_selectedMode);
    String repeatCount = repeatNum == -1 ? "" : _repeatTimeController[repeatNum].text;


    if(_selectedMode == "天"){
      text = "每隔 $repeatCount 天重複此活動";
    } else if(_selectedMode == "周"){
      String days = _selectedWeekDays
          .asMap().entries.where((entry) => entry.value)  // 將內容轉換成map，然後報流ture的部分
          .map((entry)  => "星期${weekMap[entry.key+1]}").join(", ");  // 再將true的部分轉換成文字
      text = "每隔 $repeatCount 週的$days重複此活動";
    } else if(_selectedMode == "個月"){
      String? repeatText;
      if(_selectedMonthMode == "month"){  // 選擇月份的重複日期
        repeatText = _selectedMonthDays
            .asMap().entries.where((entry) => entry.value)
            .map((entry) => "${entry.key+1} 號").join(", ");
        repeatText = "第 $repeatText重複";
      } else{
        repeatText = monthModes[_selectedMonthMode];
      }
      if(repeatCount == "1") {
        text = "每月的";
      } else {
        text = "每隔 $repeatCount 個月的";
      }

      text = "$text $repeatText此活動";
    } else if(_selectedMode == "年"){
      String? repeatText;
      if(_selectedYearMode == "year"){  // 選擇年份的重複月份
        repeatText = _selectedYearMonths
            .asMap().entries.where((entry) => entry.value)
            .map((entry) => "${entry.key+1}月").join(", ");
        repeatText = "$repeatText重複";
      } else{
        repeatText = yearModes[_selectedYearMode];
      }
      if(repeatCount == "1"){
        text = "每年的";
      } else {
        text = "每隔 $repeatCount 年的";
      }
      text = "$text $repeatText此活動";
    }

    setState(() => _repeatTitle = text);
  }

  @override
  void initState() {
    super.initState();
    int month = widget.nowTime.month;
    int week = widget.nowTime.weekday;
    int day = widget.nowTime.day;
    int weekNum = day ~/ 7 + 1;

    monthModes = {  // 月選項的字
      "day": "第$day號 重複",
      "week": "第$weekNum個星期${weekMap[week]} 重複",
      "month": "選擇要重複的日期",
    };

    yearModes = {  // 年選項的字
      "day":"$month月 $day號 重複",
      "month":"$month月的 第$weekNum個 星期${weekMap[week]} 重複",
      "year":"選取想要在 $day號重複的月份"
    };

    _selectedWeekDays[week-1] = true;
    _selectedMonthDays[day-1] = true;
    _selectedYearMonths[month-1] = true;
    _selectedEndDate = widget.nowTime;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('重複'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              print("mode: $_selectedMode");
              print("weekdays: $_selectedWeekDays");
              print("month mode: $_selectedMonthMode");
              print("months: $_selectedMonthDays");
              print("year mode: $_selectedYearMode");
              print("years: $_selectedYearMonths");
              print("-----------");
              print("duration: $_selectedDuration");
              print("repeatTimes: ${_repeatTimes.text}");
              print("EndDate: ${formatDateTime(time: _selectedEndDate)}");
              print("");
            },
            child: const Text("儲存", style: TextStyle(fontSize: 20)),
          )
        ],
      ),
      body: SingleChildScrollView(   // 滾動頁面
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildRepeatModeSection(),
              if (_selectedMode != "不重複") _buildRepeatDurationSection(),  // 非不重複才能修改次數
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatModeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _repeatTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            buildCategory(  // 用card包住
                settings: [
                  _buildListTile(  // 不重複
                      duration: "不重複",
                      selectedType: _selectedMode,
                      onSelected: (value) => setState(() {
                        _selectedMode = value;
                        _updateRepeatTitle();
                      })
                  ),
                  // 放入其他重複模式
                  ...List.generate(MODES.length, (index) {
                    String mode = MODES[index];
                    return Column(
                      children: [
                        _buildModeTileWithInput(mode, index, MODUPLIMIT[index]),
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
        const SizedBox(height: 16),
        const Text(
          '選擇重複時長',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            _buildListTile(
                duration: "永遠",
                selectedType: _selectedDuration,
                onSelected: (value) => setState(() => _selectedDuration = value)
            ),
            _buildRepeatTimes(),
            _buildToEndDate(),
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
        int index = MODES.indexOf(_selectedMode);
        if(0 <= index && index <_repeatTimeController.length) {  // 不重複不需要設定為1
          _repeatTimeController[index].text = "1";
        }
      }
      _selectedMode = mode;
      _updateRepeatTitle();
    });
  }

  Widget _buildModeTileWithInput(String mode, int index, int upLimit) {
    TextEditingController controller = _repeatTimeController[index];  // 取得指定控制器

    return ListTile(
      title: Row(
        children: [
          const Text("每"),
          Container(
            width: 30,
            margin: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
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
                int intValue = int.tryParse(value) ?? 0;
                if (intValue < 1) {
                  controller.text = "1";
                } else if (intValue > upLimit) {
                  controller.text = upLimit.toString();
                }
                // 移動光標到文本框的末尾
                controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));
                _updateRepeatTitle();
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

  Widget _buildModeDetailSelector(String mode) {
    switch (mode) {
      case '周':
        return _buildWeekDaysSelector();
      case '個月':
        return _buildMonthModeSelector();
      case '年':
        return _buildYearModeSelector();
      default:
        return Container();
    }
  }

  Widget _buildWeekDaysSelector() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (day) {
          return Flexible(
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedWeekDays[day] = !_selectedWeekDays[day];
                _updateRepeatTitle();
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  color: _selectedWeekDays[day] ? widget.eventColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Center(
                  child: systemText(text: weekMap[day+1]!, size: -2.0),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGridViewSelector({
    required int crossAxisCount, required int itemCount,
    required double widthFactor,
    required Function(int) onTap,
    required Color activateColor,
    required List<bool> selectedList,
    double textSize = -2.0,
    double paddingTop = 10,
    String prefix = "", String suffix = "",
  }) {
    return Padding(
      padding: EdgeInsets.only(top: paddingTop),
      child: LayoutBuilder(
        builder: (context, constraints){
          return SizedBox(
            width: constraints.maxWidth * widthFactor,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
              ),
              itemCount: itemCount,
              itemBuilder: (context, index){
                int value = index + 1;
                return buildSelectableItem(
                  isSelected: selectedList[index],
                  text: prefix + value.toString() + suffix,
                  textSize: textSize,
                  onTap: () => onTap(index),
                  useCircle: true,
                  activateColor: activateColor,
                );
              },
            ),
          );
        },
      )
    );
  }

  Widget _buildMonthModeSelector() {
    return Column(
      children: MONTHMODE.map((mode) {
        bool isSelected = _selectedMonthMode == mode;
        return Column(
          children: [
            buildSelectableItem(  // 放入選項
                isSelected: isSelected,
                text: monthModes[mode] ?? "",
                textSize: -2,
                onTap: () => setState(() {
                  _selectedMonthMode = mode;
                  _updateRepeatTitle();
                }),
                activateColor: widget.eventColor
            ),

            if(mode == "month" && isSelected)  // 選擇重複日期
              _buildGridViewSelector(
                crossAxisCount: 7,
                itemCount: 31,
                widthFactor: 0.8,
                onTap: (value) => setState(() {
                  _selectedMonthDays[value] = !_selectedMonthDays[value];
                  _updateRepeatTitle();
                }),
                selectedList: _selectedMonthDays,
                activateColor: widget.eventColor,
              )
          ],
        );
      }).toList(),
    );
  }

  Widget _buildYearModeSelector(){
    return Column(
      children: YEARMODE.map((mode) {
        bool isSelected = _selectedYearMode == mode;
        return Column(
          children: [
              buildSelectableItem(
                isSelected: isSelected,
                text: yearModes[mode] ?? "",
                textSize: -2,
                onTap: () => setState(() {
                  _selectedYearMode = mode;
                  _updateRepeatTitle();
                }),
                activateColor: widget.eventColor
            ),

            if(mode == "year" && isSelected)  // 選擇重複日期
              _buildGridViewSelector(
                crossAxisCount: 4,
                itemCount: 12,
                widthFactor: 0.6,
                onTap: (value) => setState(() {
                  _selectedYearMonths[value] = !_selectedYearMonths[value];
                  _updateRepeatTitle();
                }),
                selectedList: _selectedYearMonths,
                activateColor: widget.eventColor,
                suffix: "月",
              )
          ],
        );
      }).toList(),
    );
  }

  void _changeRepeatType(String type){
    setState(() {
      _selectedDuration = type;
      print(type);
    });
  }

  Widget _buildRepeatTimes() {
    String mode = "Times";
    return ListTile(
      title: Row(
        children: [
          Text(_selectedDuration == mode ? '總計次數：   ' : '具體重複次數'),
          if (_selectedDuration == mode)
            SizedBox(
              width: 50,
              child: TextField(
                controller: _repeatTimes,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 8.0),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  // 判定輸入的值是否有超出範圍
                  int intValue = int.tryParse(value) ?? 0;
                  if (intValue < 1) {
                    _repeatTimes.text = "1";
                  } else if (intValue > 999) {
                    _repeatTimes.text = "999";
                  }
                  // 移動光標到文本框的末尾
                  _repeatTimes.selection = TextSelection.fromPosition(TextPosition(offset: _repeatTimes.text.length));
                },
              ),
            ),
        ],
      ),
      leading: Radio<String>(
        value: mode,
        groupValue: _selectedDuration,
        onChanged: (String? value) => _changeRepeatType(value!),
      ),
      onTap: () => _changeRepeatType(mode),
    );
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedEndDate,
      firstDate: widget.nowTime,
      locale: const Locale('zh', 'TW'), // 设置为中文
      lastDate: DateTime(2050),
    );
    if (picked != null && picked != _selectedEndDate) {
      setState(() {
        _selectedEndDate = picked;
      });
    }
  }

  void _EndDateSetState(String? value) {
    _changeRepeatType(value!);
    if (value == "to") {
      _selectEndDate(context);
    }
  }
  Widget _buildToEndDate(){
    String mode = "to";
    return ListTile(
      title: Text(
        _selectedDuration == mode
          ? "直到 ${formatDateTime(time: _selectedEndDate, showTime: false)}"
          : '至',
      ),
      leading: Radio<String>(
        value: mode,
        groupValue: _selectedDuration,
        onChanged: (String? value) => _EndDateSetState(value),
      ),
      onTap: () => _EndDateSetState(mode),
    );
  }
}