import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
// ✅ Fix #1: Import SharedPreferences
import 'package:shared_preferences/shared_preferences.dart';

class CaffeineLogPage extends StatefulWidget {
  final String userId;
  final DateTime selectedDate;

  const CaffeineLogPage({
    super.key,
    required this.userId,
    required this.selectedDate,
  });

  @override
  State<CaffeineLogPage> createState() => _CaffeineLogPageState();
}

class _CaffeineLogPageState extends State<CaffeineLogPage> {
  final TextEditingController caffeineController = TextEditingController();
  final TextEditingController drinkNameController = TextEditingController(
    text: "Coffee",
  );
  final TextEditingController takingTimeController = TextEditingController();

  final String baseUrl = 'https://wakemate-api-4-0.onrender.com';

  @override
  void initState() {
    super.initState();
    // Default intake time
    // ⭐️ Logic adjustment: Default time should be from the selected date in HomePage, not DateTime.now()
    // This way, when a user adds a record on 11/6, the time defaults to 11/6.
    final initialTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      DateTime.now().hour, // Use current hour
      DateTime.now().minute, // Use current minute
    );
    takingTimeController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(initialTime);
  }

  @override
  void dispose() {
    caffeineController.dispose();
    drinkNameController.dispose();
    takingTimeController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    // (Your SnackBar code remains unchanged)
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(
            color == Colors.green
                ? Icons.check_circle_outline
                : Icons.error_outline,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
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
      final dt = DateFormat('yyyy-MM-dd HH:mm').parse(time);
      return dt.toIso8601String();
    } catch (e) {
      return DateTime.now().toIso8601String();
    }
  }

  /// 🔑 Key: Function to save to SharedPreferences
  Future<void> _saveToLocal(
    double caffeineAmount,
    String takingTimeString,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Get intake time 'yyyy-MM-dd HH:mm'
      final DateTime takingDateTime = DateFormat(
        'yyyy-MM-dd HH:mm',
      ).parse(takingTimeString);

      // 2. Convert to Key format used in HomePage 'yyyy-MM-dd'
      final String dateKey = DateFormat('yyyy-MM-dd').format(takingDateTime);

      // 3. Generate Key name consistent with HomePage
      final String prefsKey = 'caffeine_$dateKey';

      // 4. Get old data and accumulate
      double currentTotal = prefs.getDouble(prefsKey) ?? 0;
      double newTotal = currentTotal + caffeineAmount;

      // 5. Save new total
      await prefs.setDouble(prefsKey, newTotal);
      print(
        '[$prefsKey] Saved successfully: $newTotal mg',
      ); // Convenient for console debugging
    } catch (e) {
      print('Failed to save to SharedPreferences: $e');
      // Even if local save fails, do not block API flow, so just print the error
    }
  }

  Future<void> _submitData() async {
    final uuid = widget.userId;
    final caffeine = caffeineController.text.trim();
    final drinkName = drinkNameController.text.trim();
    final takingTime = takingTimeController.text.trim();

    if (caffeine.isEmpty || drinkName.isEmpty || takingTime.isEmpty) {
      _showSnackBar("Please fill in all fields");
      return;
    }

    final int? caffeineAmount = int.tryParse(caffeine); // Keep int
    if (caffeineAmount == null || caffeineAmount <= 0) {
      _showSnackBar("Caffeine amount must be a valid positive integer.");
      return;
    }

    final headers = {'Content-Type': 'application/json'};

    try {
      final intakeRes = await http.post(
        Uri.parse('$baseUrl/users_intake/'),
        headers: headers,
        body: jsonEncode({
          'user_id': uuid,
          'caffeine_amount': caffeineAmount,
          'drink_name': drinkName,
          'taking_timestamp': formatToISO8601(takingTime),
        }),
      );

      if (intakeRes.statusCode == 200) {
        // ✅ Fix #2: Call local save after API success
        await _saveToLocal(caffeineAmount.toDouble(), takingTime);

        _showSnackBar(
          "Caffeine intake record saved successfully!",
          // ⭐️ Style: Use the accent color defined in HomePage
          color: const Color(0xFF8BB9A1), // Soft Green-Blue
        );
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        String intakeBody =
            intakeRes.body.isNotEmpty ? intakeRes.body : "No response content";
        _showSnackBar(
          "Failed to save caffeine record: ${intakeRes.statusCode}\nResponse: $intakeBody",
        );
      }
    } catch (e) {
      _showSnackBar("Error occurred: $e");
    }
  }

  @override
  Widget build(BuildContext buildContext) {
    // ⭐️ Style: Apply colors defined in HomePage
    final Color _primaryColor = const Color(0xFF4B6B7A);
    final Color _accentColor = const Color(0xFF8BB9A1);
    final Color _bgLight = const Color(0xFFF9F9F7);

    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        title: Text(
          'Add Caffeine Record',
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 1,
        shadowColor: Colors.black12,
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Record your caffeine intake so WakeMate can provide personalized caffeine recommendations.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            TextField(
              controller: caffeineController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Caffeine Amount (mg)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                hintText: "e.g., 150",
                prefixIcon: Icon(
                  Icons.local_cafe_outlined, // ⭐️
                  color: _primaryColor, // ⭐️
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: drinkNameController,
              decoration: InputDecoration(
                labelText: 'Drink Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                hintText: 'e.g., Latte',
                prefixIcon: Icon(
                  Icons.local_drink_outlined, // ⭐️
                  color: _primaryColor, // ⭐️
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: takingTimeController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Intake Time (Tap to select)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(
                  Icons.access_time_rounded, // ⭐️
                  color: _primaryColor, // ⭐️
                ),
              ),
              onTap: () => _pickDateTime(takingTimeController),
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
                  "Save Caffeine Record",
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
