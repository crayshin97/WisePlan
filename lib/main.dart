import 'package:flutter/material.dart';
import 'package:wiseplan/setting.dart';
import 'package:wiseplan/create/create_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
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
  Future<void> _saveThemeMode(bool isDarkMode) async {  // 儲存背景主題
    final prefs = await SharedPreferences.getInstance();  // 取得本地用戶資訊
    await prefs.setBool('darkMode', isDarkMode);          // 在用戶端儲存背景主題
    setState(() {  // 改變狀態
      _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    });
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
      home: Home(saveThemeMode: _saveThemeMode),
    );
  }
}

class Home extends StatefulWidget {
  final Function(bool) saveThemeMode;
  Home({Key? key, required this.saveThemeMode}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home>{
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context){
    final List<Widget> _widgetOptions = <Widget> [
      // 頁面選項
      JourneyPage(),
      BusinessPage(),
      CreateSchedulePage(),
      Text('主題', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),),
      SettingPage(saveThemeMode: widget.saveThemeMode,),
    ];
    bool showBottomBar = _selectedIndex < 2;  // 顯示頁尾(1,2頁)

    void _onItemTapped(int index){
      // 切換頁面函數
      if(index < 2){
        // 切換頁面
        setState(() {
          _selectedIndex = index;
        });
      } else{
        // 進入的指定頁面
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => _widgetOptions.elementAt(index))
        );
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
class JourneyPage extends StatefulWidget{
  @override
  State<JourneyPage> createState() => _JourenyPageState();
}
class _JourenyPageState extends State<JourneyPage>{
  bool isSwitched = false;

  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: Center(
        // child: Switch(
        //   value: isSwitched,
        //   onChanged: (value){
        //     setState(() {
        //       isSwitched = value;
        //       print(value);
        //     });
        //   },
        //   activeTrackColor: Colors.lightGreenAccent,
        //   activeColor: Colors.green,
        // ),
      ),
    );
  }
}

class BusinessPage extends StatefulWidget{
  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage>{
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('商業'),
      ),
      body: Center(
        child: Row(
          children: [
            Text(
              "商業",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            Text(
              "測試",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.normal),
            )
          ],
        ),
      ),
    );
  }
}