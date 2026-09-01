import 'package:flutter/material.dart';

/// 🗓️ Helper สำหรับเปิด Date & Time Picker มาตรฐานภาษาไทย และเวลา 24 ชั่วโมง (Thai Standard + 24-Hour Format)
class AppDateTimePickerHelper {
  /// 📅 เปิด DatePicker ภาษาไทย มาตรฐาน พ.ศ. พร้อมดีไซน์ Cozy Cats & Soup
  static Future<DateTime?> pickThaiDate(
    BuildContext context, {
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    Color primaryColor = const Color(0xFFE07A5F),
  }) async {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2020),
      lastDate: lastDate ?? DateTime(2035),
      locale: const Locale('th', 'TH'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFFFFFDF7),
            ),
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              surface: const Color(0xFFFFFDF7),
              onSurface: const Color(0xFF3D405B),
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: const Color(0xFFFFFDF7),
              headerBackgroundColor: primaryColor,
              headerForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFFE5DDD3), width: 1.2),
              ),
              dayStyle: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
              yearStyle: const TextStyle(fontFamily: 'Prompt', fontSize: 13),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  /// ⏰ เปิด TimePicker รูปแบบ 24 ชั่วโมงมาตรฐานไทย (00:00 - 23:59)
  static Future<TimeOfDay?> pick24HourTime(
    BuildContext context, {
    required TimeOfDay initialTime,
    Color primaryColor = const Color(0xFFE07A5F),
  }) async {
    return showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          // 🇹🇭 บังคับรูปแบบเวลา 24 ชั่วโมงเสมอ
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              dialogTheme: const DialogThemeData(
                backgroundColor: Color(0xFFFFFDF7),
              ),
              colorScheme: ColorScheme.light(
                primary: primaryColor,
                onPrimary: Colors.white,
                surface: const Color(0xFFFFFDF7),
                onSurface: const Color(0xFF3D405B),
              ),
              timePickerTheme: TimePickerThemeData(
                backgroundColor: const Color(0xFFFFFDF7),
                hourMinuteColor: const Color(0xFFFAF6EE),
                hourMinuteTextColor: const Color(0xFF3D405B),
                dialHandColor: primaryColor,
                dialBackgroundColor: const Color(0xFFFAF6EE),
                dialTextColor: const Color(0xFF3D405B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xFFE5DDD3), width: 1.2),
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );
  }
}
