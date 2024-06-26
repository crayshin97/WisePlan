import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class AccountPage extends StatefulWidget {
  @override
  _AccountPageState createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _emailController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  Timer? _errorTimer;

  User? get _currentUser => _auth.currentUser;

  @override
  void dispose() {
    _emailController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        Future.delayed(Duration(seconds: 2), () {
          Navigator.of(context).pop(true);
        });
        return AlertDialog(
          title: Text('訊息'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('關閉'),
            ),
          ],
        );
      },//
    );
  }

  void _showPasswordChangeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('更改密碼'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _oldPasswordController,
                decoration: InputDecoration(labelText: '舊密碼'),
                obscureText: true,
              ),
              SizedBox(height: 8.0),
              TextField(
                controller: _newPasswordController,
                decoration: InputDecoration(labelText: '新密碼'),
                obscureText: true,
              ),
              SizedBox(height: 8.0),
              TextField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(labelText: '確認新密碼'),
                obscureText: true,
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
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _changePassword();
              },
              child: Text('確認'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _changePassword() async {
    final oldPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      _showDialog("請填寫所有欄位");
      return;
    }
    if (newPassword != confirmPassword) {
      _showDialog("新密碼兩次輸入不相同");
      return;
    }
    if (oldPassword == newPassword) {
      _showDialog("新密碼與舊密碼相同");
      return;
    }

    try {
      final email = _currentUser?.email ?? '';
      final credential = EmailAuthProvider.credential(email: email, password: oldPassword);
      await _currentUser?.reauthenticateWithCredential(credential);
      await _currentUser?.updatePassword(newPassword);
      _showDialog("密碼更改成功");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        _showDialog("舊密碼錯誤");
      } else {
        _showDialog(e.message ?? "更改密碼失敗");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "帳號管理",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          Card(
            margin: EdgeInsets.only(bottom: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_currentUser != null) ...[
                    Text('使用者UID:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4.0),
                    Text(_currentUser!.uid),
                    SizedBox(height: 16.0),
                    Text('電子信箱:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4.0),
                    Text(_currentUser!.email ?? ''),
                    SizedBox(height: 16.0),
                    Text('建立日期:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4.0),
                    Text(DateFormat('yyyy-MM-dd').format(_currentUser!.metadata.creationTime!)),
                    SizedBox(height: 16.0),
                    Text('上次登入:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4.0),
                    Text(DateFormat('yyyy-MM-dd').format(_currentUser!.metadata.lastSignInTime!)),
                  ],
                ],
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.only(bottom: 16.0),
            child: ListTile(
              title: Text(
                '更改密碼',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(Icons.lock),
              onTap: _showPasswordChangeDialog,
            ),
          ),
        ],
      ),
    );
  }
}