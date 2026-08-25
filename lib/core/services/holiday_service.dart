import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';

/// 🌐 เซอร์วิสจัดการวันหยุดนักขัตฤกษ์ (Hybrid: Online API + In-Memory & Fallback Cache)
class HolidayService {
  // Singleton Pattern
  static final HolidayService instance = HolidayService._internal();
  HolidayService._internal();

  // In-Memory Cache แยกตามปี (O(1) Lookup)
  final Map<int, List<Holiday>> _cacheByYear = {};

  /// 🚀 ดึงรายการวันหยุดของปีที่ระบุ (เช่น 2026)
  Future<List<Holiday>> getHolidays(int year) async {
    // 1. ถ้ามีใน Cache อยู่แล้ว ดึงคืนค่าทันที (O(1) ไม่ต้องต่อเน็ตซ้ำ)
    if (_cacheByYear.containsKey(year) && _cacheByYear[year]!.isNotEmpty) {
      return _cacheByYear[year]!;
    }

    try {
      // 2. ยิง API ไปที่ Nager.Date
      final url = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/TH');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        final holidays = data.map((item) => Holiday.fromJson(item as Map<String, dynamic>)).toList();
        _cacheByYear[year] = holidays;
        return holidays;
      }
    } catch (e) {
      // หากเกิดข้อผิดพลาดในการเชื่อมต่อเน็ต ให้ใช้ข้อมูล Fallback
    }

    // 3. Fallback: ข้อมูลวันหยุดไทยพื้นฐานในกรณีออฟไลน์
    final fallback = _getStaticThaiHolidays(year);
    _cacheByYear[year] = fallback;
    return fallback;
  }

  /// 🔍 ค้นหาวันหยุดของวันที่ระบุ (ถ้าไม่มีจะคืนค่า null)
  Holiday? getHolidayForDate(DateTime date, List<Holiday> holidays) {
    for (final h in holidays) {
      if (h.date.year == date.year && h.date.month == date.month && h.date.day == date.day) {
        return h;
      }
    }
    return null;
  }

  /// 🇹🇭 วันหยุดราชการไทยพื้นฐาน (Fallback ประจำปี)
  List<Holiday> _getStaticThaiHolidays(int year) {
    return [
      Holiday(date: DateTime(year, 1, 1), localName: 'วันขึ้นปีใหม่', name: "New Year's Day"),
      Holiday(date: DateTime(year, 4, 13), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(year, 4, 14), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(year, 4, 15), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(year, 5, 1), localName: 'วันแรงงานแห่งชาติ', name: 'National Labour Day'),
      Holiday(date: DateTime(year, 5, 4), localName: 'วันฉัตรมงคล', name: 'Coronation Day'),
      Holiday(date: DateTime(year, 7, 28), localName: 'วันเฉลิมพระชนมพรรษา ร.10', name: "King's Birthday"),
      Holiday(date: DateTime(year, 8, 12), localName: 'วันแม่แห่งชาติ', name: "Queen Mother's Birthday / Mother's Day"),
      Holiday(date: DateTime(year, 10, 13), localName: 'วันนวมินทรมหาราช', name: 'King Bhumibol Adulyadej Memorial Day'),
      Holiday(date: DateTime(year, 10, 23), localName: 'วันปิยมหาราช', name: 'Chulalongkorn Day'),
      Holiday(date: DateTime(year, 12, 5), localName: 'วันพ่อแห่งชาติ', name: "King Bhumibol's Birthday / Father's Day"),
      Holiday(date: DateTime(year, 12, 10), localName: 'วันรัฐธรรมนูญ', name: 'Constitution Day'),
      Holiday(date: DateTime(year, 12, 31), localName: 'วันสิ้นปี', name: "New Year's Eve"),
    ];
  }
}
