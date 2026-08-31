import 'package:flutter/material.dart';

/// 🏷️ ประเภทขององค์ประกอบบนกระดาน Focus Canvas
enum FocusElementType {
  postit,   // 📄 แผ่นโพสต์อิทบันทึกข้อความ
  pin,      // 📍 หมุดปักกระดาษ
  sticker,  // ✨ สติ๊กเกอร์ของตกแต่งน่ารัก
}

/// 🧩 Model เก็บข้อมูลองค์ประกอบ 1 ชิ้นบนกระดาน
class FocusCanvasElement {
  final String id;
  final FocusElementType type;
  final DateTime date;
  final double centerX;
  final double centerY;
  final double width;
  final String? content;       // ข้อความ (สำหรับโพสต์อิท)
  final Color? color;          // สี (สำหรับโพสต์อิท/หมุด)
  final String? iconOrAsset;   // ไอคอนหรือ SVG Asset (สำหรับสติ๊กเกอร์/หมุด)

  double get height => type == FocusElementType.postit
      ? width * (4.0 / 3.0) // โพสต์อิทคงอัตราส่วน 3:4
      : width;              // หมุด/สติ๊กเกอร์เป็นสี่เหลี่ยมจัตุรัส 1:1

  const FocusCanvasElement({
    required this.id,
    required this.type,
    required this.date,
    required this.centerX,
    required this.centerY,
    this.width = 150.0,
    this.content,
    this.color,
    this.iconOrAsset,
  });

  FocusCanvasElement copyWith({
    String? id,
    FocusElementType? type,
    DateTime? date,
    double? centerX,
    double? centerY,
    double? width,
    String? content,
    Color? color,
    String? iconOrAsset,
  }) {
    return FocusCanvasElement(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      centerX: centerX ?? this.centerX,
      centerY: centerY ?? this.centerY,
      width: width ?? this.width,
      content: content ?? this.content,
      color: color ?? this.color,
      iconOrAsset: iconOrAsset ?? this.iconOrAsset,
    );
  }
}

/// 💾 In-Memory Repository สำหรับจำองค์ประกอบในแต่ละวัน (O(1) Integer Map)
class FocusCanvasRepository {
  static final Map<int, List<FocusCanvasElement>> _store = {};

  @pragma('vm:prefer-inline')
  static int _key(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

  /// 🔍 ดึงองค์ประกอบทั้งหมดของวันที่ระบุ (O(1))
  static List<FocusCanvasElement> getElements(
    DateTime date, {
    double canvasWidth = 320.0,
    double canvasHeight = 280.0,
  }) {
    final int key = _key(date);
    final existing = _store[key];
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    // ค่าเริ่มต้น: โพสต์อิท 1 แผ่นตรงกลาง
    final defaultNote = FocusCanvasElement(
      id: 'postit_${date.millisecondsSinceEpoch}_1',
      type: FocusElementType.postit,
      date: date,
      centerX: canvasWidth > 0 ? canvasWidth / 2 : 160.0,
      centerY: canvasHeight > 0 ? canvasHeight / 2 : 140.0,
      width: 155.0,
      color: const Color(0xFFFEF9C3),
      content: '• รดน้ำต้นไม้ & ให้อาหารแมว 🌿🐱\n• สรุปงาน Master Activity',
    );
    _store[key] = [defaultNote];
    return _store[key]!;
  }

  /// 💾 บันทึกองค์ประกอบของวันนั้น (O(1))
  static void saveElements(DateTime date, List<FocusCanvasElement> elements) {
    _store[_key(date)] = elements;
  }
}
