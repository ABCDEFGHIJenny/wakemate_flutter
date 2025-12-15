import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const DemoCalendarApp());
}

/// ============ 假資料（A/B） ============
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

class DemoCalendarApp extends StatelessWidget {
  const DemoCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Calendar App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primaryColor: const Color(0xFF4A90E2), // 主色藍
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
      home: const CalendarHomePage(),
    );
  }
}

class CalendarHomePage extends StatefulWidget {
  const CalendarHomePage({super.key});

  @override
  State<CalendarHomePage> createState() => _CalendarHomePageState();
}

class _CalendarHomePageState extends State<CalendarHomePage> {
  String currentUser = "A";
  DateTime focusedDay = DateTime.now();
  DateTime selectedDay = DateTime.now();
  CalendarFormat calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final userSchedule = fakeSchedules[currentUser]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("出門"),
        actions: [
          // A/B 切換隱藏於 AppBar 菜單
          PopupMenuButton<String>(
            icon: const Icon(Icons.person_outline, color: Colors.black87),
            onSelected: (value) {
              setState(() => currentUser = value);
            },
            itemBuilder:
                (_) => const [
                  PopupMenuItem(value: "A", child: Text("使用者 A")),
                  PopupMenuItem(value: "B", child: Text("使用者 B")),
                ],
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddScheduleDialog(context),
        backgroundColor: const Color(0xFF4A90E2),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8),
          child: Column(
            children: [
              // -------- 小尺寸日曆 ----------
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: focusedDay,
                  calendarFormat: calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      selectedDay = selected;
                      focusedDay = focused;
                      calendarFormat = CalendarFormat.week;
                    });
                  },
                  onFormatChanged: (format) {
                    setState(() => calendarFormat = format);
                  },
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  daysOfWeekHeight: 20,
                  rowHeight: 38,
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: const Color(0xFF4A90E2),
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    outsideDaysVisible: false,
                    defaultTextStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 當天日期標題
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

              // 行程列表
              Expanded(
                child:
                    userSchedule.isEmpty
                        ? Center(
                          child: Text(
                            "今天沒有行程",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                        : ListView.separated(
                          itemCount: userSchedule.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 8),
                          itemBuilder:
                              (_, idx) => _buildScheduleCard(userSchedule[idx]),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------- 卡片 UI -------------------
  Widget _buildScheduleCard(Map<String, String> item) {
    Color colorBar;
    switch (item["shoe"]) {
      case "拖鞋":
        colorBar = Colors.amber.shade400;
        break;
      case "運動鞋":
        colorBar = const Color(0xFF4A90E2);
        break;
      case "皮鞋":
        colorBar = Colors.grey.shade700;
        break;
      default:
        colorBar = Colors.grey.shade300;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 60,
            decoration: BoxDecoration(
              color: colorBar,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${item["start"]} - ${item["end"]}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    // "${item["title"]}  ${item["shoe"]}",
                    "${item["title"]}",
                    style: const TextStyle(fontSize: 30),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------- 新增行程 dialog -------------------
  void _openAddScheduleDialog(BuildContext context) async {
    String title = "";
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    String shoe = "拖鞋";

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setStateDialog) {
            return AlertDialog(
              title: const Text("新增行程（Demo）"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      onChanged: (v) => title = v,
                      decoration: const InputDecoration(
                        hintText: "活動名稱",
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: ctx2,
                                initialTime: TimeOfDay.now(),
                              );
                              if (t != null)
                                setStateDialog(() => startTime = t);
                            },
                            child: Text(
                              startTime == null
                                  ? "開始時間"
                                  : startTime!.format(ctx2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: ctx2,
                                initialTime: TimeOfDay.now(),
                              );
                              if (t != null) setStateDialog(() => endTime = t);
                            },
                            child: Text(
                              endTime == null ? "結束時間" : endTime!.format(ctx2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: shoe,
                      items: const [
                        DropdownMenuItem(value: "拖鞋", child: Text("拖鞋")),
                        DropdownMenuItem(value: "運動鞋", child: Text("運動鞋")),
                        DropdownMenuItem(value: "皮鞋", child: Text("皮鞋")),
                      ],
                      onChanged: (v) => setStateDialog(() => shoe = v ?? "拖鞋"),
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
                    Navigator.pop(ctx2);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text("新增完成")));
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

  // 日期格式
  String _formatDate(DateTime d) =>
      "${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}";
}
