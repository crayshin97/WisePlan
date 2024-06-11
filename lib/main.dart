import 'package:flutter/material.dart';
import 'package:wiseplan/common_function.dart';
import 'package:wiseplan/setting.dart';
import 'package:wiseplan/create/create_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:wiseplan/data.dart';

void main(){
  Intl.defaultLocale = 'zh-TW';
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}
class _MyAppState extends State<MyApp>{
  ThemeMode _themeMode = ThemeMode.system;  // 取得系統主題的亮度模式(背景主題)

  @override
  void initState(){
    // 初始化
    super.initState();
    _loadThemeMode();
  }
  Future<void> _loadThemeMode() async {  // 載入背景主題
    final prefs = await SharedPreferences.getInstance();  // 取得本地用戶資訊
    final isDarkMode = prefs.getBool('darkMode') ?? false; // 取得用戶儲存的背景主題
    setState(() {  // 改變狀態
      _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    });
  }
  void _saveThemeMode(bool isDarkMode) async {  // 儲存背景主題
    final prefs = await SharedPreferences.getInstance();  // 取得本地用戶資訊
    await prefs.setBool('darkMode', isDarkMode);          // 在用戶端儲存背景主題
  }
  void _onThemeModeChanged(bool isDarkMode){
    setState(() => _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('zh', 'TW'), // 支持中文
      ],
      home: Home(
          saveThemeMode: _saveThemeMode,
          onThemeModeChanged: _onThemeModeChanged),
    );
  }
}

class Home extends StatefulWidget {
  final Function(bool) saveThemeMode;
  final void Function(bool) onThemeModeChanged;
  Home({
    Key? key,
    required this.saveThemeMode,
    required this.onThemeModeChanged,
  }) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home>{
  int _selectedIndex = 0;
  List<Widget> _widgetOptions = [];

  @override
  Widget build(BuildContext context){
    final List<Widget> _widgetOptions = <Widget> [
      // 頁面選項
      CalendarPage(key: UniqueKey()),
      JourneyPage(),
      CreateSchedulePage(),
      BusinessPage(),
      SettingPage(saveThemeMode: widget.saveThemeMode, onThemeModeChanged: widget.onThemeModeChanged),
    ];
    bool showBottomBar = _selectedIndex < 2;  // 顯示頁尾(1,2頁)

    void _onItemTapped(int index) async{
      // 切換頁面函數
      if(index < 2){
        // 切換頁面
        setState(() {
          _selectedIndex = index;
        });
      } else{
        // 進入的指定頁面
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => _widgetOptions.elementAt(index))
        );

        if(result == true){
          setState(() {
            _widgetOptions[0] = CalendarPage(key: UniqueKey()); // 重新创建 CalendarPage
            _selectedIndex = 0; // 切换回日历页面
          });
        }
      }
    }

    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: showBottomBar ? BottomBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ) : null,
    );
  }
}

class BottomBar extends StatelessWidget{
  // 頁尾導覽列
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomBar({
    // 取得變數
    Key? key,
    required this.selectedIndex,
    required this.onItemTapped,
  }) : super(key: key);

  @override
  Widget build(BuildContext context){
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month),
          label: '行程',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search),
          label: '搜尋',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add),
          label: '建立',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications),
          label: '通知',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: '設定',
        ),
      ],
      currentIndex: selectedIndex,
      selectedItemColor: Colors.amber[800],  // 選中的顏色-橘色
      unselectedItemColor: Colors.blue,      // 為選中的顏色-藍色
      onTap: onItemTapped,
    );
  }
}

// ---- 測試頁面 ---
class JourneyPage extends StatefulWidget {
  @override
  State<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends State<JourneyPage> {
  List<Schedule> _allEvents = [];
  List<Schedule> _searchResults = [];
  TextEditingController _searchController = TextEditingController();
  FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    ScheduleDatabase db = ScheduleDatabase();
    List<Schedule> schedules = await db.getAllSchedule();
    setState(() {
      _allEvents = schedules;
      _searchResults = schedules;
    });
  }

  void _searchEvents(String query) {
    final results = _allEvents.where((event) {
      final name = event.name.toLowerCase().replaceAll(' ', '');
      final searchQuery = query.toLowerCase().replaceAll(' ', '');
      return name.contains(searchQuery);
    }).toList();
    setState(() {
      _searchResults = results;
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final DateFormat formatter = DateFormat('yyyy/MM/dd HH:mm');
    return formatter.format(dateTime);
  }

  void _clearSearch() {
    _searchController.clear();
    _searchEvents('');
  }

  void _onEventTap(Schedule event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(event.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('開始時間: ${_formatDateTime(event.startDateTime)}'),
              Text('結束時間: ${_formatDateTime(event.endDateTime)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CreateSchedulePage(schedule: event)),
                );

                if (result == true) {
                  _loadSchedules();
                }

                Navigator.of(context).pop();
              },
              child: Text('編輯'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('關閉'),
            ),
          ],
        );
      },
    );
  }

  void _hideKeyboard() {
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('搜尋'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      labelText: '關鍵字',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
                    ),
                    onChanged: _searchEvents,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.keyboard_hide),
                  onPressed: _hideKeyboard,
                ),
              ],
            ),
          ),
          Expanded(
            child: _searchResults.isEmpty
                ? Center(child: Text('沒有搜尋結果。'))
                : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final event = _searchResults[index];
                return ListTile(
                  title: Text(event.name),
                  subtitle: Text('${_formatDateTime(event.startDateTime)} - ${_formatDateTime(event.endDateTime)}'),
                  onTap: () => _onEventTap(event),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ---- 行程操作 ---
class BusinessPage extends StatefulWidget{
  @override
  State<BusinessPage> createState() => _BusinessPageState();
}
class _BusinessPageState extends State<BusinessPage>{
  int times = 0;
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('商業'),
      ),
      body: Center(
        child: Column(
          children: [
            ListTile(
              title: Text(times.toString()),
              onTap: () async {
                List<DataConvertible> schedules = await ScheduleDatabase().getAllSchedule();
                schedules.forEach((schedule) => print(schedule));
                print("");
                setState(() {
                  times += 1;
                });
              },
            ),
            ListTile(
              title: Text("刪除"),
              onTap: () async {
                ScheduleDatabase db = ScheduleDatabase();
                await db.deleteAllSchedules();
                setState(() {});
              },
            )
          ],
        ),
      ),
    );
  }
}


class CalendarPage extends StatefulWidget {
  final Key? key;

  CalendarPage({this.key}): super(key: key);
  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selectedDate = DateTime.now();
  List<Schedule> events = [];

  @override
  void initState(){
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {   // 載入行程
    ScheduleDatabase db = ScheduleDatabase();
    List<Schedule> schedules = await db.getAllSchedule();
    setState(() {
      events = schedules;
    });
  }

  void _onHorizontalDrag(DragEndDetails details) {  // 左右滑動，調整月份
    if (details.primaryVelocity! < 0) {
      // Swipe left to increase month
      setState(() {
        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
      });
    } else if (details.primaryVelocity! > 0) {
      // Swipe right to decrease month
      setState(() {
        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
      });
    }
  }

  void _onDayPressed(BuildContext context, DateTime date) {
    List<Schedule> dayEvents = events.where((event) {
      DateTime start = DateTime(event.startDateTime.year, event.startDateTime.month, event.startDateTime.day);  // 取得開始日期
      DateTime end = DateTime(event.endDateTime.year, event.endDateTime.month, event.endDateTime.day);          // 取得結束日期
      return date.isAtSameMomentAs(start) ||
          (date.isAfter(start) && date.isBefore(end)) ||
          date.isAtSameMomentAs(end);
    }).toList();

    Navigator.push(  // 進入當天行程
      context,
      MaterialPageRoute(
        builder: (context) => EventPage(date: date, events: dayEvents),
      ),
    ).then((_) => _loadSchedules());  // 重新載入
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMM().format(_selectedDate)),
      ),
      body: GestureDetector(
        onHorizontalDragEnd: _onHorizontalDrag,
        child: Column(
          children: [
            WeekdayHeader(),
            SizedBox(height: 5),
            Expanded(
              child: CalendarGrid(
                selectedDate: _selectedDate,
                events: events,
                onDayPressed: _onDayPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeekdayHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: ['日', '一', '二', '三', '四', '五', '六'].map((day) {
        return Expanded(
          child: Container(
            alignment: Alignment.center,
            // decoration: BoxDecoration(
            //   border: Border.all(color: Colors.grey),
            // ),
            padding: EdgeInsets.all(8.0),
            child: Text(day, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }
}

class CalendarGrid extends StatelessWidget {
  final DateTime selectedDate;
  final List<Schedule> events;
  final Function(BuildContext, DateTime) onDayPressed;

  CalendarGrid({
    required this.selectedDate,
    required this.events,
    required this.onDayPressed,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(selectedDate.year, selectedDate.month);
    final startingWeekday = firstDayOfMonth.weekday % 7;
    final totalDays = daysInMonth + startingWeekday;
    final weeks = (totalDays / 7).ceil();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellHeight = constraints.maxHeight / weeks;
        final cellWidth = constraints.maxWidth / 7;
        final maxEvents = (cellHeight / 20).floor()-2;

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: cellWidth / cellHeight,
          ),
          itemBuilder: (context, index) {
            if (index < startingWeekday || index >= daysInMonth + startingWeekday) {
              return Container();
            } else {
              final day = index - startingWeekday + 1;
              final date = DateTime(selectedDate.year, selectedDate.month, day);
              final isSaturday = date.weekday == DateTime.saturday;
              final isSunday = date.weekday == DateTime.sunday;

              final dayEvents = events.where((event) {
                DateTime start = DateTime(event.startDateTime.year, event.startDateTime.month, event.startDateTime.day);
                DateTime end = DateTime(event.endDateTime.year, event.endDateTime.month, event.endDateTime.day);
                return date.isAtSameMomentAs(start) ||
                    (date.isAfter(start) && date.isBefore(end)) ||
                    date.isAtSameMomentAs(end);
              }).toList();

              return GestureDetector(
                onTap: () => onDayPressed(context, date),
                child: Container(
                  // decoration: BoxDecoration(
                  //   border: Border.all(color: Colors.transparent),
                  // ),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            day.toString(),
                            style: TextStyle(
                              color: isSaturday ? Colors.blue : isSunday ? Colors.red : null,
                            ),
                          ),
                        ),
                        ...dayEvents.take(maxEvents).map((event) {
                          bool isAllDay = event.eventType == EventType.allDay || event.eventType == EventType.multiDayAllDay;
                          Color eventColor = event.eventColor;
                          print(eventColor);
                          return Container(
                            width: double.infinity,
                            color: isAllDay ? event.eventColor : Colors.transparent,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                event.name,
                                style: TextStyle(
                                  color: isAllDay ? null : eventColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              );
            }
          },
          itemCount: weeks * 7,
        );
      },
    );
  }
}

class EventPage extends StatelessWidget {
  final DateTime date;
  final List<Schedule> events;

  EventPage({required this.date, required this.events});

  String getEventTypeText(EventType eventType, DateTime startTime, DateTime endTime){
    switch(eventType){
      case EventType.singleDay:  // 一天之內:顯示時間
        return DateFormat('HH:mm').format(startTime) + ' ~ ' + DateFormat('HH:mm').format(endTime);
      case EventType.allDay:  // 整天:顯示整天
        return "整天";
      case EventType.multiDay:  // 多天:顯示範圍日期跟時間
        return DateFormat('M月d日 HH:mm').format(startTime) + ' ~ ' + DateFormat('M月d日 HH:mm').format(endTime);
      case EventType.multiDayAllDay:  // 多天整天:顯示範圍日期
        return DateFormat('M月d日').format(startTime) + ' ~ ' + DateFormat('M月d日').format(endTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat("M月d日").format(date)),
      ),
      body: ListView(
        children: events.map((event) {
          return ListTile(
            title: Text(event.name),
            subtitle:Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(getEventTypeText(event.eventType, event.startDateTime, event.endDateTime)),
                Text(event.remarks),
              ],
            ),
            tileColor: event.eventColor,
            onTap: () => _onEventTap(context, event),
          );
        }).toList(),
      ),
    );
  }

  void _onEventTap(BuildContext context, Schedule event) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventDetailPage(event: event),
      ),
    );

    if (result == true) {
      // 需要更新日历
      Navigator.pop(context, true); // 返回上一级并传递需要更新的结果
    }
  }
}

class EventDetailPage extends StatelessWidget {
  final Schedule event;

  EventDetailPage({required this.event});

  void _copyEvent(BuildContext context) {
    // 复制操作
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Event copied')));
  }

  void _editEvent(BuildContext context) async{
    // 编辑操作
    print("編輯");
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateSchedulePage(schedule: event))
    );
    if (result == true){
      print('編輯完成');
      Navigator.pop(context, true);
    }
  }

  void _deleteEvent(BuildContext context) async{
    // 删除操作
    final bool? confirmDelete = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('確定要將此活動刪除嗎'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('刪掉'),
            ),
          ],
        );
      },
    );

    if(confirmDelete == true){
      ScheduleDatabase db = ScheduleDatabase();
      await db.delete(event.id!);
      Navigator.pop(context, true);
    }
  }

  Widget _buildDateTime(EventType eventType, DateTime dateTime){
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            formatDateTime(time: dateTime, showYear: false, showTime: false),
            style: TextStyle(fontSize: 20),
          ),
          SizedBox(height: 10),
          if(eventType == EventType.singleDay || eventType == EventType.multiDay)
            Text(
              DateFormat("HH:mm").format(dateTime),
              style: TextStyle(fontSize: 20),
            )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${event.name}', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Row(
              children: [
                _buildDateTime(event.eventType, event.startDateTime),
                Container(
                  width: 40,
                  child: Icon(Icons.arrow_forward),
                ),
                _buildDateTime(event.eventType, event.endDateTime),
              ],
            ),
            SizedBox(height: 20),
            Text(
              '備註： ' + (event.remarks.isEmpty ? "無備註" : event.remarks),
              style: TextStyle(fontSize: 20),
            ),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _copyEvent(context),
                  child: Text('複製'),
                ),
                ElevatedButton(
                  onPressed: () => _editEvent(context),
                  child: Text('修改'),
                ),
                ElevatedButton(
                  onPressed: () => _deleteEvent(context),
                  child: Text('刪除'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
