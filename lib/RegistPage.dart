import 'package:flutter/material.dart';
import 'package:wiseplan/userDataBase.dart'; // 更新引用

class RegistPage extends StatelessWidget {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final UserDatabase dbHelper = UserDatabase(); // 更新引用

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('註冊')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: "帳號"),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: "密碼"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            TextField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: "確認密碼"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    String username = _usernameController.text;
                    String password = _passwordController.text;
                    String confirmPassword = _confirmPasswordController.text;

                    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
                      _showDialog(context, '錯誤', '請填寫完整資訊');
                    } else if (password != confirmPassword) {
                      _showDialog(context, '錯誤', '密碼不一致');
                    } else {
                      Map<String, dynamic> user = {
                        'username': username,
                        'password': password,
                      };
                      await dbHelper.insertUser(user);
                      Navigator.pop(context);
                    }
                  },
                  child: Text("註冊"),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("返回"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('確定'),
            ),
          ],
        );
      },
    );
  }
}
