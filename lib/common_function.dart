import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const Map<int, String> weekMap = {1: "一", 2:"二", 3:"三", 4:"四", 5:"五", 6:"六", 7:"日"};  // 星期中文映射

String formatDateTime(DateTime time){   // 時間格式化輸出
  return "${time.year}年${time.month}月${time.day}日 周${weekMap[time.weekday]} ${NumberFormat('00').format(time.hour)}:${NumberFormat('00').format(time.minute)}";
}

Widget systemText({required String text, double size = 0.0}){
  return Text(text, style: TextStyle(fontSize: 16.0 + size));
}

Widget buildSelectableItem({
  Alignment align = Alignment.center,
  required bool isSelected,
  required String text,
  double textSize = 0.0,
  required VoidCallback onTap,
  required Color activateColor,
  double radius = 8.0,
  bool useCircle = false,
}){
  return GestureDetector(
    onTap: onTap,
    child: Container(
      alignment: align,
      padding: EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: isSelected ? activateColor : Colors.transparent,
        shape: useCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: useCircle ? null : BorderRadius.circular(radius),
      ),
      child: systemText(text: text, size: textSize),
    ),
  );
}

Widget buildCategory({
  required List<Widget> settings,
  String title = "",
  double titlePadding = 16.0,
  double titleSize = 20.0
}) {
  // 設定主題
  return Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if(title.isNotEmpty)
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

Widget buildTextField({  // 建立文字框
  required TextEditingController controller,
  required IconData icon,
  required Color color,
  required String hintText,
  double componentHeight = 50.0,
}) {
  return Container(
    height: componentHeight,
    child: Row(
      children: [
        Icon(icon, color: color),
        SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(fontSize: 16),
              border: InputBorder.none,
            ),
          ),
        )
      ],
    ),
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