import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Schedule> _allEvents = [];// 儲存所有行程的列表
  List<Schedule> _searchResults = []; // 儲存搜尋結果的列表
  final TextEditingController _searchController = TextEditingController();// 搜尋框的控制器
  final FocusNode _focusNode = FocusNode(); // 焦點節點，用於控制鍵盤顯示和隱藏

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    _loadSchedules();// 初始化時載入行程
  }

  // 初始化 Firebase
  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp();
  }

  // 從 Firebase 載入行程
  Future<void> _loadSchedules() async {
    final scheduleRef = FirebaseDatabase.instance.ref('schedules');
    final snapshot = await scheduleRef.once();
    final Map<dynamic, dynamic>? schedules = snapshot.snapshot.value as Map<dynamic, dynamic>?;
    if (schedules != null) {
      setState(() {
        _allEvents = schedules.values.map((e) => Schedule.fromMap(e)).toList();
        _searchResults = _allEvents; // 初始化時將所有行程顯示為搜尋結果
      });
    }
  }

  // 根據關鍵字搜尋行程
  void _searchEvents(String query) {
    final results = _allEvents.where((event) {
      final name = event.name.toLowerCase().replaceAll(' ', '');
      final searchQuery = query.toLowerCase().replaceAll(' ', '');
      return name.contains(searchQuery);
    }).toList();
    setState(() {
      _searchResults = results;
    });
  }

  // 格式化日期和時間
  String _formatDateTime(DateTime dateTime) {
    final DateFormat formatter = DateFormat('yyyy/MM/dd HH:mm');
    return formatter.format(dateTime);
  }

  // 清空搜尋框並顯示所有行程
  void _clearSearch() {
    _searchController.clear();
    _searchEvents('');
  }

  // 當行程被點擊時顯示詳細信息
  void _onEventTap(Schedule event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(event.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('開始時間: ${_formatDateTime(event.startDateTime)}'),
              Text('結束時間: ${_formatDateTime(event.endDateTime)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('關閉'),
            ),
          ],
        );
      },
    );
  }

  // 隱藏鍵盤
  void _hideKeyboard() {
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('搜尋'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      labelText: '關鍵字',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
                    ),
                    onChanged: _searchEvents, // 當文字改變時觸發搜尋
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.keyboard_hide),
                  onPressed: _hideKeyboard,
                ),
              ],
            ),
          ),
          Expanded(
            child: _searchResults.isEmpty
                ? const Center(child: Text('沒有搜尋結果。')) // 如果沒有搜尋結果，顯示提示
                : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final event = _searchResults[index];
                return ListTile(
                  title: Text(event.name),
                  subtitle: Text('${_formatDateTime(event.startDateTime)} - ${_formatDateTime(event.endDateTime)}'),
                  onTap: () => _onEventTap(event), // 點擊行程顯示詳細信息
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Schedule {
  final String name;
  final DateTime startDateTime;
  final DateTime endDateTime;

  Schedule({required this.name, required this.startDateTime, required this.endDateTime});

  factory Schedule.fromMap(Map<dynamic, dynamic> map) {
    return Schedule(
      name: map['name'] as String,
      startDateTime: DateTime.parse(map['startDateTime'] as String),
      endDateTime: DateTime.parse(map['endDateTime'] as String),
    );
  }
}

