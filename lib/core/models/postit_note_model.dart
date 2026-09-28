import 'package:flutter/material.dart';

/// 📌 Model เก็บข้อมูลของแผ่นโพสต์อิทประจำวัน
@Deprecated('Use FocusCanvasElement instead')
class PostitNote {
  final String id;
  final DateTime date;
  final double centerX;  // 📍 พิกัดจุดศูนย์กลาง X
  final double centerY;  // 📍 พิกัดจุดศูนย์กลาง Y
  final double width;     // 📏 ความกว้าง (ความสูง = width * 4 / 3)
  final String content;   // 📝 ข้อความบนโพสต์อิท
  final Color color;      // 🎨 สีโพสต์อิท

  double get height => width * (4.0 / 3.0); // อัตราส่วน 3:4

  const PostitNote({
    required this.id,
    required this.date,
    required this.centerX,
    required this.centerY,
    this.width = 155.0,
    this.content = '• โน้ตเตือนใจ 🌿',
    this.color = const Color(0xFFFEF9C3), // สีเหลืองพาสเทลเริ่มต้น
  });

  PostitNote copyWith({
    String? id,
    DateTime? date,
    double? centerX,
    double? centerY,
    double? width,
    String? content,
    Color? color,
  }) {
    return PostitNote(
      id: id ?? this.id,
      date: date ?? this.date,
      centerX: centerX ?? this.centerX,
      centerY: centerY ?? this.centerY,
      width: width ?? this.width,
      content: content ?? this.content,
      color: color ?? this.color,
    );
  }
}

/// 💾 In-Memory Repository สำหรับจำพิกัดจุดศูนย์กลางและรายการโพสต์อิทในแต่ละวัน
@Deprecated('Use FocusRepository / FocusCanvasElement instead')
class PostitRepository {
  static final Map<String, List<PostitNote>> _store = {};

  static String _key(DateTime date) => '${date.year}-${date.month}-${date.day}';

  /// 🔍 ดึงรายการโพสต์อิททั้งหมดของวันที่ระบุ
  static List<PostitNote> getPostits(DateTime date, {required double canvasWidth, required double canvasHeight}) {
    final key = _key(date);
    return _store[key] ?? const [];
  }

  /// 💾 บันทึกรายการโพสต์อิททั้งหมดของวันนั้น
  static void savePostits(DateTime date, List<PostitNote> notes) {
    _store[_key(date)] = notes;
  }
}
