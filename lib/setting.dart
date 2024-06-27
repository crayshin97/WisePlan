import 'package:flutter/material.dart';
import 'package:wiseplan/common_function.dart';
import 'package:wiseplan/StartPage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wiseplan/accountPage.dart'; // 確保您已經導入 account.dart

class SettingPage extends StatefulWidget {
  final Function(bool) saveThemeMode;
  final void Function(bool) onThemeModeChanged;

  const SettingPage({
    super.key,
    required this.saveThemeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool showLunar = false;
  bool showWeek = false;
  bool showWeather = false;
  bool useNotify = false;
  bool useShock = false;

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('確認'),
          content: Text('您確定要登出嗎？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // 關閉對話框
                await FirebaseAuth.instance.signOut(); // 執行登出操作
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => StartPage()), // 跳轉到登入頁面
                );
              },
              child: Text('登出'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "App 設定",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(8.0),
        children: <Widget>[
          buildCategory(
            title: "通知設定",
            settings: [
              buildSwitchListTile(
                  title: systemText(text: "APP通知"),
                  value: useNotify,
                  onChange: (value) {
                    setState(() => useNotify = value);
                  }),
              buildSwitchListTile(
                title: systemText(text: "震動"),
                value: useShock,
                onChange: (value) {
                  setState(() => useShock = value);
                },
              ),
            ],
          ), // 通知設定

          buildCategory(
            title: "顯示設定",
            settings: [
              buildSwitchListTile(
                title: systemText(text: "深色模式"),
                value: Theme.of(context).brightness == Brightness.dark,
                onChange: (value) async {
                  await widget.saveThemeMode(value);
                  widget.onThemeModeChanged(value);
                },
              ),
            ],
          ), // 顯示設定

          buildCategory(
            title: "帳號設定",
            settings: [
              ListTile(
                title: Text(
                  '帳號管理',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: Icon(Icons.account_circle),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => AccountPage()), // 跳轉到帳號管理頁面
                  );
                },
              ),
              ListTile(
                title: Text(
                  '登出',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                trailing: Icon(Icons.exit_to_app, color: Colors.red),
                onTap: _showLogoutDialog,
              ),
            ],
          ), // 帳號設定
        ],
      ),
    );
  }
}
