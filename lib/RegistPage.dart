import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wiseplan/common_function.dart';

class RegistPage extends StatelessWidget {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> register(BuildContext context) async {
    String username = _usernameController.text;
    String email = _emailController.text;
    String password = _passwordController.text;
    String confirmPassword = _confirmPasswordController.text;

    if(username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showDialog(context, '錯誤', '請填寫完整資訊');
      return;
    } else if(password != confirmPassword){
      _showDialog(context, '錯誤', '密碼不一致');
      return;
    }
    try{
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      await userCredential.user!.sendEmailVerification();  // 發送驗證郵件
      await _auth.signOut(); // 註冊成功後登出用戶
      _showDialog(context, "成功", '註冊成功: ${userCredential.user!.email}\n要記得驗證您的電子郵件', isSuccessful: true);
    } on FirebaseAuthException catch (e) {
      String errorMessage = getErrorMessage(e.code);
      _showDialog(context, '錯誤', '註冊失敗: $errorMessage');
    }
  }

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
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: "使用者名稱"),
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
                  onPressed: () => Navigator.pop(context),
                  child: Text("返回"),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => register(context),
                  child: Text("註冊"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content, {bool isSuccessful = false}) {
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
                if(isSuccessful){
                  Navigator.of(context).pop();
                }
              },
              child: Text('確定'),
            ),
          ],
        );
      },
    );
  }
}
