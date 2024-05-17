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