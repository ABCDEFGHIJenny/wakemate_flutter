import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; // Must import 'dart:convert' to use utf8.decode
import 'dart:async';
import 'package:intl/intl.dart';

// --- Data Model (Shared with CaffeineHistoryPage) ---
class UserDayData {
  final List<dynamic> wakePeriods; // Target Wake Periods
  final List<dynamic> sleepCycles; // Sleep Periods
  final List<dynamic> caffeineIntakes; // Caffeine Intake

  UserDayData({
    required this.wakePeriods,
    required this.sleepCycles,
    required this.caffeineIntakes,
  });

  bool get isEmpty =>
      wakePeriods.isEmpty && sleepCycles.isEmpty && caffeineIntakes.isEmpty;
}

class UserInputHistoryPage extends StatefulWidget {
  final String userId;
  final DateTime selectedDate;

  const UserInputHistoryPage({
    super.key,
    required this.userId,
    required this.selectedDate,
  });

  @override
  State<UserInputHistoryPage> createState() => _UserInputHistoryPageState();
}

class _UserInputHistoryPageState extends State<UserInputHistoryPage> {
  // Define colors and styles
  final Color _primaryColor = const Color(0xFF1F3D5B);
  final Color _accentColor = const Color(0xFF5E91B3);
  final Color _backgroundColor = const Color(0xFFF0F2F5);
  final Color _cardColor = Colors.white;
  final Color _textColor = const Color(0xFF424242);
  final String baseUrl =
      'https://wakemate-api-4-0.onrender.com'; // API Base URL

  late Future<UserDayData> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserInputHistory();
  }

  // --- Data Fetching and Filtering Logic ---

  // ✅ Fix: Subtract 8 hours here
  DateTime? _parseAndLocalize(String? datetimeStr) {
    if (datetimeStr == null || datetimeStr.isEmpty) return null;
    try {
      // 1. Parse API UTC time string
      final parsedTime = DateTime.parse(datetimeStr);
      // 2. Convert to local time (This step automatically adds 8 hours)
      final localTime = parsedTime.toLocal();
      // 3. Subtract 8 hours manually as requested
      return localTime.subtract(const Duration(hours: 8));
    } catch (e) {
      print('Error parsing or adjusting time: $e');
      return null;
    }
  }

  bool _isDateInRange(DateTime dateTime, DateTime dateStart, DateTime dateEnd) {
    return dateTime.isAfter(
          dateStart.subtract(const Duration(milliseconds: 1)),
        ) &&
        dateTime.isBefore(dateEnd);
  }

  Future<List<dynamic>> _fetchData(
    String endpoint,
    String userId,
    String dateQuery,
  ) async {
    try {
      final url = '$baseUrl/$endpoint/?user_id=$userId&date=$dateQuery';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // 🚨 Fix: Use response.bodyBytes and utf8.decode for forced UTF-8 decoding
        final String decodedBody = utf8.decode(response.bodyBytes);
        return json.decode(decodedBody) as List<dynamic>;
      } else {
        // 🚨 Fix: Error message also needs decoding
        final String decodedErrorBody = utf8.decode(response.bodyBytes);
        print('API Error for $endpoint: ${response.statusCode}');
        print('API Error Body: $decodedErrorBody');
        // If API returns 404/204 status codes indicating no data, treat as empty list
        return [];
      }
    } catch (e) {
      print('Network Error for $endpoint: $e');
      // If network error occurs, throw exception for FutureBuilder to handle
      throw Exception('Unable to connect to $endpoint: $e');
    }
  }

  /// Fetch user input history data from API
  Future<UserDayData> _fetchUserInputHistory() async {
    final dateQuery = DateFormat('yyyy-MM-dd').format(widget.selectedDate);
    final userId = widget.userId;

    // Send three requests concurrently
    final List<List<dynamic>> rawResults = await Future.wait([
      _fetchData(
        'users_wake',
        userId,
        dateQuery,
      ).catchError((_) => []), // Catch error and return empty list
      _fetchData('users_sleep', userId, dateQuery).catchError((_) => []),
      _fetchData('users_intake', userId, dateQuery).catchError((_) => []),
    ]);

    final rawWakePeriods = rawResults[0];
    final rawSleepCycles = rawResults[1];
    final rawCaffeineIntakes = rawResults[2];

    // --- Data Filtering (Local Time Filter) ---
    final dateStart = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final dateEnd = dateStart.add(const Duration(days: 1));

    // Wake Periods (Filtered by target_start_time)
    final filteredWake =
        rawWakePeriods.where((item) {
          final localStart = _parseAndLocalize(
            item['target_start_time'] as String?,
          );
          return localStart != null &&
              _isDateInRange(localStart, dateStart, dateEnd);
        }).toList();

    // Sleep Cycles (Filtered by sleep_end_time to determine the day)
    final filteredSleep =
        rawSleepCycles.where((item) {
          final localEnd = _parseAndLocalize(item['sleep_end_time'] as String?);
          return localEnd != null &&
              _isDateInRange(localEnd, dateStart, dateEnd);
        }).toList();

    // Caffeine Intake (Filtered by taking_timestamp)
    final filteredIntake =
        rawCaffeineIntakes.where((item) {
          final localTake = _parseAndLocalize(
            item['taking_timestamp'] as String?,
          );
          return localTake != null &&
              _isDateInRange(localTake, dateStart, dateEnd);
        }).toList();

    return UserDayData(
      wakePeriods: filteredWake,
      sleepCycles: filteredSleep,
      caffeineIntakes: filteredIntake,
    );
  }

  // --- UI Building Blocks (Rest remains unchanged) ---

  Widget _buildDataRow({
    required IconData icon,
    required String title,
    required String content,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 90,
            child: Text(
              "$title:",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textColor.withOpacity(0.8),
              ),
            ),
          ),
          Expanded(
            child: Text(
              content,
              style: TextStyle(fontSize: 14, color: _textColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Row(
        children: [
          Icon(icon, color: _primaryColor, size: 28),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard({
    required String title,
    required IconData icon,
    required List<dynamic> dataList,
    required String isEmptyMessage,
    required Widget Function(dynamic item) buildItem,
  }) {
    return Card(
      color: _cardColor,
      elevation: 2.0,
      margin: const EdgeInsets.only(top: 8, bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _primaryColor, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            if (dataList.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  isEmptyMessage,
                  style: TextStyle(color: _textColor.withOpacity(0.5)),
                ),
              )
            else
              ...dataList.map((item) => buildItem(item)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySection(IconData icon, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 80, color: _accentColor.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColor.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "Please return to home page, click 'Add Record' button, and select the corresponding period to record.",
            style: TextStyle(fontSize: 14, color: _textColor.withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat(
      'yyyy/MM/dd',
    ).format(widget.selectedDate);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          "$formattedDate Input History",
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _primaryColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<UserDayData>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: _primaryColor),
                  const SizedBox(height: 16),
                  Text(
                    "Loading input data for this date...",
                    style: TextStyle(color: _textColor),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return _buildEmptySection(
              Icons.error_outline,
              "Error loading input history:\n${snapshot.error}",
            );
          } else if (snapshot.hasData) {
            final UserDayData userData = snapshot.data!;

            if (userData.isEmpty) {
              return Center(
                child: _buildEmptySection(
                  Icons.sentiment_dissatisfied,
                  "No input records for this date.",
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                _buildSectionTitle(
                  Icons.person_pin_outlined,
                  "Your Input History",
                ),

                // 1. Actual Sleep Cycle
                _buildInputCard(
                  title: "Actual Sleep Cycle",
                  icon: Icons.bedtime_outlined,
                  dataList: userData.sleepCycles,
                  isEmptyMessage: "No actual sleep records",
                  buildItem: (item) {
                    final start = _parseAndLocalize(
                      item['sleep_start_time'] as String?,
                    );
                    final end = _parseAndLocalize(
                      item['sleep_end_time'] as String?,
                    );

                    if (start == null || end == null) return const SizedBox();

                    final duration = end.difference(start);
                    final hours = duration.inHours;
                    final minutes = duration.inMinutes % 60;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDataRow(
                          icon: Icons.arrow_right_alt,
                          title: "Start Time",
                          content: DateFormat('MM/dd HH:mm').format(start),
                          iconColor: _accentColor,
                        ),
                        _buildDataRow(
                          icon: Icons.arrow_right_alt,
                          title: "End Time",
                          content: DateFormat('MM/dd HH:mm').format(end),
                          iconColor: _accentColor,
                        ),
                        _buildDataRow(
                          icon: Icons.timer,
                          title: "Duration",
                          content: "${hours}h ${minutes}m",
                          iconColor: _accentColor,
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),

                // 2. Target Wake Periods
                _buildInputCard(
                  title: "Target Wake Periods",
                  icon: Icons.access_time_filled,
                  dataList: userData.wakePeriods,
                  isEmptyMessage: "No target wake period records",
                  buildItem: (item) {
                    final start = _parseAndLocalize(
                      item['target_start_time'] as String?,
                    );
                    final end = _parseAndLocalize(
                      item['target_end_time'] as String?,
                    );

                    if (start == null || end == null) return const SizedBox();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDataRow(
                          icon: Icons.wb_sunny_outlined,
                          title: "Start Time",
                          content: DateFormat('MM/dd HH:mm').format(start),
                          iconColor: _accentColor,
                        ),
                        _buildDataRow(
                          icon: Icons.wb_sunny_outlined,
                          title: "End Time",
                          content: DateFormat('MM/dd HH:mm').format(end),
                          iconColor: _accentColor,
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),

                // 3. Caffeine Intake
                _buildInputCard(
                  title: "Caffeine Intake",
                  icon: Icons.local_cafe_outlined,
                  dataList: userData.caffeineIntakes,
                  isEmptyMessage: "No caffeine intake records",
                  buildItem: (item) {
                    final time = _parseAndLocalize(
                      item['taking_timestamp'] as String?,
                    );
                    final amount = item['caffeine_amount'] ?? 'N/A';
                    final name = item['drink_name'] ?? 'Unknown Drink';

                    if (time == null) return const SizedBox();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDataRow(
                          icon: Icons.schedule,
                          title: "Time",
                          content: DateFormat('MM/dd HH:mm').format(time),
                          iconColor: _accentColor,
                        ),
                        _buildDataRow(
                          icon: Icons.spa,
                          title: "Content",
                          content: "$name ($amount mg)",
                          iconColor: _accentColor,
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 30),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
