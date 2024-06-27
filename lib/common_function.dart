import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:wiseplan/data.dart';
import 'package:wiseplan/MainPage.dart';

const Map<int, String> weekMap = {1: "一", 2:"二", 3:"三", 4:"四", 5:"五", 6:"六", 7:"日"};  // 星期中文映射
const MaxYear = 2100;
const List<Color> colorOption = [
  Color(0xFFF44336),  // 紅色
  Color(0xFF4CAF50),  // 綠色
  Color(0xFF2196F3),  // 藍色
  Color(0xFFA98721),  // 黃色
  Color(0xC0FF9800),  // 橘色
  Color(0xFF9C27B0),  // 紫色
  Color(0xFF9E9E9E),  // 灰色
];
bool isSameDay(DateTime date1, DateTime date2){
  return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
}
String formatDateTime({required DateTime time, bool showYear=true, bool showTime=true}){   // 時間格式化輸出
  String result = "";

  if(showYear){
    result += "${time.year}年";
  }
  result += "${time.month}月${time.day}日 周${weekMap[time.weekday]}";

  if(showTime) {
    result += " ${NumberFormat('00').format(time.hour)}:${NumberFormat('00').format(time.minute)}";
  }
  return result;
}

Text systemText({required String text, double size = 0.0}){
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
      padding: const EdgeInsets.symmetric(vertical: 8.0),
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
  required Text title,
  double switchScale = 1.0,
  required bool value,
  required ValueChanged<bool> onChange,
  IconData? icon,
  Color? color,
}){
  return ListTile(
    leading: icon != null ? Icon(icon, color: color) : null,
    title: title,
    trailing: Transform.scale(
      scale: switchScale,
      child: Switch(
        value: value,
        onChanged: onChange,
      ),
    ),
    onTap: () => onChange(!value),
  );
}

Widget buildTextField({  // 建立文字框
  required TextEditingController controller,
  required IconData icon,
  required Color color,
  required String hintText,
  double componentHeight = 50.0,
}) {
  return SizedBox(
    height: componentHeight,
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 16),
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

String getErrorMessage(String errorCode) {
  switch (errorCode) {
    case 'email-already-in-use':
      return '此電子郵件地址已被註冊';
    case 'invalid-email':
      return '無效的電子郵件地址';
    case 'operation-not-allowed':
      return '不允許此操作';
    case 'weak-password':
      return '密碼太弱，請選擇一個更強的密碼';
    default:
      return '未知錯誤，請稍後再試';
  }
}

class ScheduleService {
  final DatabaseReference _databaseReference = FirebaseDatabase.instance.reference();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ScheduleDatabase _scheduleDatabase = ScheduleDatabase();

  Future<List<Schedule>> loadSchedules() async {
    List<Schedule> schedules = [];

    // 从本地数据库加载行程
    // List<Schedule> localSchedules = await _scheduleDatabase.getAllSchedule();
    // schedules.addAll(localSchedules);

    // 从 Firebase 加载行程并合并到 schedules 列表中
    final User? user = _auth.currentUser;
    if (user != null) {
      DatabaseReference userSchedulesRef = _databaseReference.child('schedules').child(user.uid);
      userSchedulesRef.keepSynced(true); // 确保数据同步

      try {
        DatabaseEvent event = await userSchedulesRef.once();
        DataSnapshot snapshot = event.snapshot;
        if (snapshot.value != null) {
          Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
          List<Schedule> firebaseSchedules = data.entries.map((entry) {
            Map<String, dynamic> scheduleMap = Map<String, dynamic>.from(entry.value as Map);
            return Schedule.fromMap(scheduleMap);
          }).toList();
          schedules.addAll(firebaseSchedules); // 合并 Firebase 数据
        }
      } catch (error) {
        print('获取数据时出错: $error');
      }
    }
    return schedules;
  }
}

String getEventTypeText(EventType eventType, DateTime startTime, DateTime endTime, {bool newLine = false, oneDayWhole = false, bool allDayWhole = false}) {
  switch (eventType) {
    case EventType.singleDay: // 一天之內:顯示時間
      return DateFormat(oneDayWhole ? 'M月d日 HH:mm' : 'HH:mm').format(startTime) +
          (newLine ? "\n" : ' ~ ') +
          DateFormat(newLine && oneDayWhole ? 'M月d日 HH:mm' : 'HH:mm').format(endTime);
    case EventType.allDay: // 整天:顯示整天
      return allDayWhole ? DateFormat('M月d日').format(startTime) : '整天';
    case EventType.multiDay: // 多天:顯示範圍日期跟時間
      return DateFormat('M月d日 HH:mm').format(startTime) +
          (newLine ? "\n" : ' ~ ') + DateFormat('M月d日 HH:mm').format(endTime);
    case EventType.multiDayAllDay: // 多天整天:顯示範圍日期
      return DateFormat('M月d日').format(startTime) + (newLine ? "\n" : ' ~ ') +
          DateFormat('M月d日').format(endTime);
  }
}