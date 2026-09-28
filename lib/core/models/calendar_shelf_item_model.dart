import 'package:flutter/material.dart';
import '../utils/color_utils.dart';
import 'calendar_style.dart';

/// 📌 คลาสเก็บข้อมูลของปฏิทินแต่ละอันบนหิ้ง (Core Data Model)
class CalendarShelfItem {
  final String? id;             // รหัสเล่มปฏิทิน (UUID จาก Database)
  final CalendarStyle style;    // สไตล์ของปฏิทิน (เช่น basic1, basic2)
  final String title;           // ข้อความบนป้ายชื่อ
  final Color? headerColor;     // สีแถบด้านบน (ถ้าไม่ใส่จะใช้สีเริ่มต้นของสไตล์)
  final String? customStandSvg; // ขาตั้งไม้พิเศษ (ถ้าไม่ใส่จะใช้ขาตั้งเริ่มต้น)
  final int orderIndex;         // ลำดับการวางบนหิ้ง (เรียงจากซ้ายไปขวา)
  final VoidCallback? onTap;    // คำสั่งพิเศษเมื่อกดคลิก
  final VoidCallback? onLongPress; // คำสั่งเมื่อแตะค้าง (Long Press)

  const CalendarShelfItem({
    this.id,
    required this.style,
    required this.title,
    this.headerColor,
    this.customStandSvg,
    this.orderIndex = 0,
    this.onTap,
    this.onLongPress,
  });

  CalendarShelfItem copyWith({
    String? id,
    CalendarStyle? style,
    String? title,
    Color? headerColor,
    String? customStandSvg,
    int? orderIndex,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  }) {
    return CalendarShelfItem(
      id: id ?? this.id,
      style: style ?? this.style,
      title: title ?? this.title,
      headerColor: headerColor ?? this.headerColor,
      customStandSvg: customStandSvg ?? this.customStandSvg,
      orderIndex: orderIndex ?? this.orderIndex,
      onTap: onTap ?? this.onTap,
      onLongPress: onLongPress ?? this.onLongPress,
    );
  }

  /// แปลงเป็น Map (JSON Map สำหรับ Supabase Database & SQLite)
  Map<String, dynamic> toMap({String? userId, int? orderIndex}) {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'style': style == CalendarStyle.basic2 ? 'basic2' : 'basic1',
      'header_color': headerColor != null
          ? ColorUtils.toHex(headerColor!)
          : '#E07A5F',
      'custom_stand_svg': customStandSvg,
      'order_index': orderIndex ?? this.orderIndex,
    };
  }

  /// สร้าง CalendarShelfItem จาก Map (รองรับ snake_case และ camelCase จาก Supabase)
  factory CalendarShelfItem.fromMap(Map<String, dynamic> map) {
    CalendarStyle parseStyle(dynamic val) {
      if (val is String) {
        final clean = val.toLowerCase().trim();
        if (clean == 'basic2' || clean == 'basic_2' || clean == 'แขวนผนัง') {
          return CalendarStyle.basic2;
        }
      }
      return CalendarStyle.basic1;
    }

    return CalendarShelfItem(
      id: map['id']?.toString(),
      style: parseStyle(map['style']),
      title: (map['title'] ?? '').toString(),
      headerColor: ColorUtils.parse(map['header_color'] ?? map['color'] ?? map['headerColor']),
      customStandSvg: (map['custom_stand_svg'] ?? map['customStandSvg']) as String?,
      orderIndex: (map['order_index'] as num?)?.toInt() ?? 0,
    );
  }
}
