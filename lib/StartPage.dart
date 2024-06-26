import 'package:flutter/material.dart';
import 'package:wiseplan/MainPage.dart';
import 'package:wiseplan/RegistPage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StartPage extends StatelessWidget {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();

  Future<void> _login(BuildContext context) async {
    String email = _emailController.text;
    String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showDialog(context, "錯誤", "請輸入帳號和密碼");
      return;
    }

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user!.emailVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => MainPage(user: userCredential.user)),
        );//
      } else {
        _showDialog(context, '錯誤', '請先驗證您的電子郵件');
        await _auth.signOut();
      }
    } on FirebaseAuthException catch (e) {
      _showDialog(context, '錯誤', '帳號或密碼錯誤');
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    String email = _emailController.text.trim();

    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      _showDialog(context, '錯誤', '請輸入正確的電子信箱格式');
      return;
    }

    try {
      // 檢查信箱是否存在於 Firebase 中
      List<String> signInMethods = await _auth.fetchSignInMethodsForEmail(email);

      if (signInMethods.isNotEmpty) {
        await _auth.sendPasswordResetEmail(email: email); // 发送重设密码的验证邮件
        _showDialog(context, '成功', '重設密碼信件已發送');
        // 增加延迟以确保成功消息显示完整
        await Future.delayed(Duration(seconds: 2));
        Navigator.of(context).pop(); // 關閉對話框
      } else {
        _showDialog(context, '錯誤', '找不到該電子郵件的帳戶');
      }
    } on FirebaseAuthException catch (e) {
      _showDialog(context, '錯誤', '發送失敗，請稍後再試');
    }
  }

  void _showSignInMethodsDialog(BuildContext context, List<String> methods) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Firebase 登入方法'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('信箱: ${_emailController.text}'),
              SizedBox(height: 10),
              Text('登入方法:'),
              SizedBox(height: 5),
              for (String method in methods)
                Text('- $method'),
            ],
          ),
          actions: [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'WisePlan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black45,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: <Color>[Colors.blue, Colors.purple],
                    ).createShader(Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "email"),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "密碼"),
                obscureText: true,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => _login(context),
                    child: Text("登入"),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => RegistPage()),
                      );
                    },
                    child: Text("註冊"),
                  ),
                ],
              ),
              SizedBox(height: 20),
              TextButton(
                onPressed: () => _resetPasswordDialog(context),
                child: Text("忘記密碼"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('重設密碼'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _emailController,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "輸入電子信箱"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _resetPassword(context),
                child: Text("發送驗證信"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('取消'),
            ),
          ],
        );
      },
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        Future.delayed(Duration(seconds: 2), () {
          Navigator.of(context).pop(true);
        });
        return AlertDialog(
          title: Text(title),
          content: Text(content),
        );
      },
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: StartPage(),
  ));
}
