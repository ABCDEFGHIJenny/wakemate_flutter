import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const MinimalCalendarDemo());
}

class MinimalCalendarDemo extends StatelessWidget {
  const MinimalCalendarDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minimal Calendar Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 超簡約：白底、細字、低飽和色
        scaffoldBackgroundColor: Colors.white,
        primaryColor: Colors.black,
        appBarTheme: const AppBarTheme(
          color: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
          titleMedium: TextStyle(color: Colors.black87),
        ),
      ),
      home: const CalendarHome(),
    );
  }
}

/// ========== 假資料（A / B） ===========
/// 每位使用者的 schedule 為 list of maps
final Map<String, List<Map<String, String>>> fakeSchedules = {
  "A": [
    {"start": "09:00", "end": "10:00", "title": "購物", "shoe": "運動鞋"},
    {"start": "11:00", "end": "12:00", "title": "吃午餐", "shoe": "拖鞋"},
    {"start": "13:00", "end": "16:00", "title": "上課", "shoe": "皮鞋"},
    {"start": "18:00", "end": "19:00", "title": "健身房運動", "shoe": "運動鞋"},
  ],
  "B": [
    {"start": "08:00", "end": "15:00", "title": "上班", "shoe": "皮鞋"},
    {"start": "18:00", "end": "19:00", "title": "健身房運動", "shoe": "運動鞋"},
  ],
};

class CalendarHome extends StatefulWidget {
  const CalendarHome({super.key});

  @override
  State<CalendarHome> createState() => _CalendarHomeState();
}

class _CalendarHomeState extends State<CalendarHome> {
  String currentUser = "A";
  DateTime focusedDay = DateTime.now();
  DateTime selectedDay = DateTime.now();
  CalendarFormat calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    // 這裡 demo 用：每個 user 的 list 都顯示為「當天」的行程（不用依真實日期）
    final List<Map<String, String>> userList = fakeSchedules[currentUser]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("簡約日曆 Demo"),
        // 左右都留白，AppBar 為白底、黑字（超簡約）
        elevation: 0,
        actions: [],
      ),

      // 右下 +，打開新增行程（Demo，不會儲存）
      floatingActionButton: FloatingActionButton(
        elevation: 4,
        backgroundColor: Colors.black,
        onPressed: () => _openAddDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8),
          child: Column(
            children: [
              // --------- user 切換（極簡形式） ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildUserButton("A"),
                  const SizedBox(width: 8),
                  _buildUserButton("B"),
                ],
              ),

              const SizedBox(height: 10),

              // --------- 小日曆 ----------
              Container(
                // 淡淡的分隔線與圓角，保持極簡
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: focusedDay,
                  calendarFormat: calendarFormat,
                  headerStyle: const HeaderStyle(
                    titleCentered: true,
                    formatButtonVisible: false,
                    titleTextStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    leftChevronVisible: true,
                    rightChevronVisible: true,
                  ),
                  daysOfWeekHeight: 20,
                  rowHeight: 38, // 小尺寸設定
                  selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                  onDaySelected: (day, focused) {
                    setState(() {
                      selectedDay = day;
                      focusedDay = focused;
                      // 點日期切換成 week view（較像當日/日程視圖）
                      calendarFormat = CalendarFormat.week;
                    });
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      calendarFormat = format;
                    });
                  },
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: const TextStyle(fontSize: 12),
                    todayTextStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: const TextStyle(color: Colors.white),
                    outsideDaysVisible: false,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // --------- 當天日期標題（簡約） ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${_formatDate(selectedDay)} 的行程",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "使用者 $currentUser",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // --------- 當天行程列表（卡片極簡風） ----------
              Expanded(
                child:
                    userList.isEmpty
                        ? Center(
                          child: Text(
                            "今天沒有行程",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                        : ListView.separated(
                          itemCount: userList.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, idx) {
                            final item = userList[idx];
                            return _buildMinimalCard(item);
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 極簡卡片：左側時間、右側內容（無多餘裝飾）
  Widget _buildMinimalCard(Map<String, String> item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 時間欄
          SizedBox(
            width: 88,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${item["start"]} - ${item["end"]}",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item["shoe"] ?? "",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // 分隔
          const VerticalDivider(
            width: 16,
            thickness: 1,
            color: Color(0xFFF0F0F0),
          ),

          // 內容欄（標題）
          Expanded(
            child: Text(
              item["title"] ?? "",
              style: const TextStyle(fontSize: 14),
            ),
          ),

          // 極簡 icon（根據鞋子）
          Icon(
            _shoeIcon(item["shoe"] ?? ""),
            size: 20,
            color: Colors.grey.shade700,
          ),
        ],
      ),
    );
  }

  // 使用者切換按鈕（極簡）
  Widget _buildUserButton(String user) {
    final bool active = currentUser == user;
    return GestureDetector(
      onTap: () {
        setState(() => currentUser = user);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.black : Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          "使用者 $user",
          style: TextStyle(
            color: active ? Colors.white : Colors.black87,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // 開啟新增行程 dialog（Demo，不儲存）
  Future<void> _openAddDialog(BuildContext context) async {
    String title = "";
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    String selectedShoe = "拖鞋";

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setDialogState) {
            // 小型表單
            return AlertDialog(
              title: const Text("新增行程"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 活動名稱
                    TextField(
                      onChanged: (v) => title = v,
                      decoration: const InputDecoration(
                        hintText: "活動名稱",
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 開始時間（TimePicker）
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: ctx2,
                                initialTime: TimeOfDay.now(),
                              );
                              if (t != null)
                                setDialogState(() => startTime = t);
                            },
                            child: Text(
                              startTime == null
                                  ? "選擇開始時間"
                                  : startTime!.format(ctx2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: ctx2,
                                initialTime: TimeOfDay.now(),
                              );
                              if (t != null) setDialogState(() => endTime = t);
                            },
                            child: Text(
                              endTime == null
                                  ? "選擇結束時間"
                                  : endTime!.format(ctx2),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // 鞋子下拉
                    DropdownButtonFormField<String>(
                      value: selectedShoe,
                      items: const [
                        DropdownMenuItem(value: "拖鞋", child: Text("拖鞋")),
                        DropdownMenuItem(value: "運動鞋", child: Text("運動鞋")),
                        DropdownMenuItem(value: "皮鞋", child: Text("皮鞋")),
                      ],
                      onChanged:
                          (v) => setDialogState(() => selectedShoe = v ?? "拖鞋"),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx2),
                  child: const Text("取消"),
                ),
                TextButton(
                  onPressed: () {
                    // Demo：我們不做儲存，只顯示一個簡單的提示並關閉
                    Navigator.pop(ctx2);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("新增完成（Demo，未儲存）")));
                  },
                  child: const Text("完成"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 極簡日期字串
  String _formatDate(DateTime d) {
    return "${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}";
  }

  // 極簡鞋子 icon 對應
  IconData _shoeIcon(String shoe) {
    switch (shoe) {
      case "拖鞋":
        return Icons.beach_access;
      case "運動鞋":
        return Icons.directions_run;
      case "皮鞋":
        return Icons.work;
      default:
        return Icons.circle;
    }
  }
}
