import 'package:flutter/material.dart';

Widget buildCategory({
  required String title,
  required List<Widget> settings,
  double titlePadding = 16.0,
  double titleSize = 20.0
}) {
  // 設定主題
  return Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.all(titlePadding),
          child: Text(title, style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.bold),),
        ),
        ...settings,  // 放入所有設定
      ],
    ),
  );
}

Widget buildSwitchListTile({
  required String title,
  required bool value,
  required Function(bool) onChange,
  double textSize = 18.0,
}) {
  return SwitchListTile(
    title: Text(
      title,
      style: TextStyle(fontSize: textSize),
    ),
    value: value,
    onChanged: onChange,
  );
}

void showErrorDialog(BuildContext context, String message) {
  // 跳出錯誤訊息框
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('錯誤'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('確定'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}