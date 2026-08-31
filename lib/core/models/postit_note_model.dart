import 'package:flutter/material.dart';

/// 📌 Model เก็บข้อมูลของแผ่นโพสต์อิทประจำวัน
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
class PostitRepository {
  static final Map<String, List<PostitNote>> _store = {};

  static String _key(DateTime date) => '${date.year}-${date.month}-${date.day}';

  /// 🔍 ดึงรายการโพสต์อิททั้งหมดของวันที่ระบุ (ถ้ายังไม่มีจะสร้างแผ่นแรกให้อยู่กึ่งกลาง)
  static List<PostitNote> getPostits(DateTime date, {required double canvasWidth, required double canvasHeight}) {
    final key = _key(date);
    if (_store.containsKey(key) && _store[key]!.isNotEmpty) {
      return _store[key]!;
    }

    final newNote = PostitNote(
      id: 'postit_${date.millisecondsSinceEpoch}_1',
      date: date,
      centerX: canvasWidth > 0 ? canvasWidth / 2 : 160.0,
      centerY: canvasHeight > 0 ? canvasHeight / 2 : 140.0,
      width: 155.0,
      content: '• รดน้ำต้นไม้ & ให้อาหารแมวตอนเช้า 🌿🐱\n• สรุปงาน Master Activity App\n• นัดคุยทีมบ่าย 2',
      color: const Color(0xFFFEF9C3),
    );
    _store[key] = [newNote];
    return _store[key]!;
  }

  /// 💾 บันทึกรายการโพสต์อิททั้งหมดของวันนั้น
  static void savePostits(DateTime date, List<PostitNote> notes) {
    _store[_key(date)] = notes;
  }
}
