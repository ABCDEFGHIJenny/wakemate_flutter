import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
// ✅ Fix #1: Import SharedPreferences (uncommented)
import 'package:shared_preferences/shared_preferences.dart';

class ActualSleepTimePage extends StatefulWidget {
  final String userId;
  final DateTime selectedDate;

  const ActualSleepTimePage({
    super.key,
    required this.userId,
    required this.selectedDate,
  });

  @override
  State<ActualSleepTimePage> createState() => _ActualSleepTimePageState();
}

class _ActualSleepTimePageState extends State<ActualSleepTimePage> {
  // Controllers
  final TextEditingController sleepStartController = TextEditingController();
  final TextEditingController sleepEndController = TextEditingController();

  final String baseUrl = 'https://wakemate-api-4-0.onrender.com';

  // 🎨 Color Variables (Apply HomePage style)
  final Color _primaryColor = const Color(0xFF4B6B7A); // Dark Grayish Blue
  final Color _accentColor = const Color(0xFF8BB9A1); // Soft Green-Blue
  final Color _bgLight = const Color(0xFFF9F9F7); // Off-White

  @override
  void initState() {
    super.initState();
    _loadInitialTimes();
  }

  void _loadInitialTimes() {
    final now = widget.selectedDate;

    // Default "Sleep Start Time" to 23:00 the previous night
    sleepStartController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(DateTime(now.year, now.month, now.day - 1, 23, 0));

    // Default "Sleep End Time" to 07:00 today
    sleepEndController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(DateTime(now.year, now.month, now.day, 7, 0));
  }

  @override
  void dispose() {
    sleepStartController.dispose();
    sleepEndController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    // (Your SnackBar code remains unchanged)
    final snackBar = SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// Show Date+Time Picker
  Future<void> _pickDateTime(TextEditingController controller) async {
    // (Your _pickDateTime code remains unchanged)
    DateTime initialDateTime;
    try {
      initialDateTime = DateFormat('yyyy-MM-dd HH:mm').parse(controller.text);
    } catch (e) {
      initialDateTime = DateTime.now();
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null) return;

    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );
    if (pickedTime == null) return;

    DateTime finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    controller.text = DateFormat('yyyy-MM-dd HH:mm').format(finalDateTime);
  }

  /// Convert yyyy-MM-dd HH:mm to ISO8601
  String formatToISO8601(String time) {
    // (Your formatToISO8601 code remains unchanged)
    try {
      // Assuming user input is local time, converting to UTC for API submission
      final dt = DateFormat('yyyy-MM-dd HH:mm').parse(time, true);
      return dt.toIso8601String();
    } catch (e) {
      return DateTime.now().toIso8601String();
    }
  }

  Future<void> _submitData() async {
    final uuid = widget.userId;
    final sleepStartTimeText = sleepStartController.text.trim();
    final sleepEndTimeText = sleepEndController.text.trim();

    if (sleepStartTimeText.isEmpty || sleepEndTimeText.isEmpty) {
      _showSnackBar("Please select both sleep start and end times.");
      return;
    }

    // Validate time sequence
    late DateTime dtStart, dtEnd;
    try {
      dtStart = DateFormat('yyyy-MM-dd HH:mm').parse(sleepStartTimeText);
      dtEnd = DateFormat('yyyy-MM-dd HH:mm').parse(sleepEndTimeText);
      if (dtEnd.isBefore(dtStart)) {
        _showSnackBar(
          "End time cannot be earlier than start time. Please check the date and time.",
          color: Colors.red,
        );
        return;
      }
      if (dtEnd.difference(dtStart).inDays > 2) {
        _showSnackBar(
          "Sleep duration is too long (over 48 hours). Please verify.",
          color: Colors.red,
        );
        return;
      }
    } catch (e) {
      _showSnackBar(
        "Time format error. Please select again.",
        color: Colors.red,
      );
      return;
    }

    // Convert to ISO8601
    final sleepStartTimeISO = formatToISO8601(sleepStartTimeText);
    final sleepEndTimeISO = formatToISO8601(sleepEndTimeText);

    final headers = {'Content-Type': 'application/json'};

    try {
      final sleepRes = await http.post(
        Uri.parse('$baseUrl/users_sleep/'),
        headers: headers,
        body: jsonEncode({
          'user_id': uuid,
          'sleep_start_time': sleepStartTimeISO,
          'sleep_end_time': sleepEndTimeISO,
        }),
      );

      if (sleepRes.statusCode == 200) {
        // ✅ Fix #2: Call new success handler function
        await _handleSuccessfulSave(dtStart, dtEnd);

        if (mounted) {
          // Close page after successful submission
          Navigator.of(context).pop();
        }
      } else {
        String sleepBody =
            sleepRes.body.isNotEmpty ? sleepRes.body : "No response content";
        _showSnackBar(
          "Failed to save sleep record: ${sleepRes.statusCode}\nResponse: $sleepBody",
        );
      }
    } catch (e) {
      _showSnackBar("Error occurred: $e");
    }
  }

  // ✅ Fix #3: New function replacing _calculateAndShowSleepDuration
  // Responsible for calculating, saving to SharedPreferences, and showing SnackBar
  Future<void> _handleSuccessfulSave(DateTime dtStart, DateTime dtEnd) async {
    try {
      final duration = dtEnd.difference(dtStart);

      // 1. Calculate total hours (double)
      final double totalHours = duration.inMinutes / 60.0;

      // 2. Prepare SharedPreferences
      final prefs = await SharedPreferences.getInstance();

      // 3. Generate Key (Based on "End Date", consistent with HomePage logic)
      final String dateKey = DateFormat('yyyy-MM-dd').format(dtEnd);
      final String prefsKey = 'sleep_$dateKey';

      // 4. Save total hours
      // Note: Sleep records are typically overwritten, not accumulated
      await prefs.setDouble(prefsKey, totalHours);
      print('[$prefsKey] Saved successfully: $totalHours hours'); // For debug

      // 5. Show success message (original logic)
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      _showSnackBar(
        "Sleep record saved successfully!\n😴 Total Duration: $hours hours $minutes minutes",
        color: _accentColor, // ⭐️ Use style color
      );
    } catch (e) {
      _showSnackBar(
        "Data format error, unable to calculate or save duration.",
        color: Colors.orange,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 Apply HomePage style
    return Scaffold(
      backgroundColor: _bgLight, // ⭐️
      appBar: AppBar(
        title: Text(
          'Add Actual Sleep Time',
          style: TextStyle(
            color: _primaryColor,
            fontWeight: FontWeight.bold,
          ), // ⭐️
        ),
        backgroundColor: Colors.white.withOpacity(0.9), // ⭐️
        elevation: 1,
        shadowColor: Colors.black12,
        iconTheme: IconThemeData(color: _primaryColor), // ⭐️
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Please enter your actual sleep start time and wake up time to record a complete sleep cycle.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // 1. Sleep Start Time
            TextField(
              controller: sleepStartController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Sleep Start Time (Tap to select)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(
                  Icons.bedtime_outlined,
                  color: _primaryColor,
                ), // ⭐️
                hintText: 'e.g., 2025-11-05 23:00',
              ),
              onTap: () => _pickDateTime(sleepStartController),
            ),

            const SizedBox(height: 16),

            // 2. Sleep End Time
            TextField(
              controller: sleepEndController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Sleep End Time (Tap to select)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(
                  Icons.access_time_rounded, // ⭐️
                  color: _primaryColor,
                ),
                hintText: 'e.g., 2025-11-06 07:00',
              ),
              onTap: () => _pickDateTime(sleepEndController),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor, // ⭐️
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                icon: const Icon(Icons.save),
                label: const Text(
                  "Save Sleep Cycle",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
