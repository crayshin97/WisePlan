import 'package:flutter/material.dart';

class SettingPage extends StatefulWidget{
  final Function(bool) saveThemeMode;
  SettingPage({Key? key, required this.saveThemeMode}) : super(key: key);

  @override
  State<SettingPage> createState() => _SettingPageState();
}
class _SettingPageState extends State<SettingPage>{
  bool showLunar = false;
  bool showWeek = false;
  bool showWeather = false;

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "App 設定",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(  // 返回上一頁
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(8.0),
        children: <Widget>[
          _buildCategory(
            title: "基本設定",
            settings: [
              _buildSwitchListTile(
                title: "農曆",
                value: showLunar,
                onChange: (value){setState(() => showLunar=value);}
              ),
              _buildSwitchListTile(
                  title: "週數",
                  value: showWeek,
                  onChange: (value){setState(() => showWeek=value);}
              ),
              _buildSwitchListTile(
                  title: "天氣",
                  value: showWeather,
                  onChange: (value){setState(() => showWeather=value);}
              ),

            ],
          ), // 基本設定
          _buildCategory(
            title: "通知設定",
            settings: [

            ],
          ), // 通知設定
          _buildCategory(
            title: "顯示設定",
            settings: [
              _buildSwitchListTile(
                title: "深色模式",
                value: Theme.of(context).brightness == Brightness.dark,
                onChange: (value){setState(() => widget.saveThemeMode(value));}
              ),
            ]
          ), // 顯示設定
        ],
      ),
    );
  }
}

Widget _buildCategory({
  required String title,
  required List<Widget> settings,
}) {
  // 設定主題
  return Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
        ),
        ...settings,  // 放入所有設定
      ],
    ),
  );
}

Widget _buildSwitchListTile({
  required String title,
  required bool value,
  required Function(bool) onChange,
}) {
  return SwitchListTile(
    title: Text(
      title,
      style: TextStyle(fontSize: 18),
    ),
    value: value,
    onChanged: onChange,
  );
}