import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';

/// 🌐 เซอร์วิสจัดการวันหยุดนักขัตฤกษ์ (Online API + Pre-seeded In-Memory Cache)
class HolidayService {
  // Singleton Pattern
  static final HolidayService instance = HolidayService._internal();
  HolidayService._internal();

  // In-Memory Cache แยกตามปี (O(1) Lookup)
  // 💡 ฝังข้อมูลตั้งต้น (Pre-seeded Cache) สำหรับทดสอบบนเครื่องที่ไม่มีอินเทอร์เน็ต
  final Map<int, List<Holiday>> _cacheByYear = {
    2026: [
      Holiday(date: DateTime(2026, 1, 1), localName: 'วันขึ้นปีใหม่', name: "New Year's Day"),
      Holiday(date: DateTime(2026, 3, 3), localName: 'วันมาฆบูชา', name: 'Makha Bucha Day'),
      Holiday(date: DateTime(2026, 4, 6), localName: 'วันจักรี', name: 'Chakri Memorial Day'),
      Holiday(date: DateTime(2026, 4, 13), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2026, 4, 14), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2026, 4, 15), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2026, 5, 1), localName: 'วันแรงงานแห่งชาติ', name: 'National Labour Day'),
      Holiday(date: DateTime(2026, 5, 4), localName: 'วันฉัตรมงคล', name: 'Coronation Day'),
      Holiday(date: DateTime(2026, 5, 31), localName: 'วันวิสาขบูชา', name: 'Visakha Bucha Day'),
      Holiday(date: DateTime(2026, 7, 28), localName: 'วันเฉลิมพระชนมพรรษา ร.10', name: "King's Birthday"),
      Holiday(date: DateTime(2026, 7, 29), localName: 'วันอาสาฬหบูชา', name: 'Asanha Bucha Day'),
      Holiday(date: DateTime(2026, 7, 30), localName: 'วันเข้าพรรษา', name: 'Buddhist Lent Day'),
      Holiday(date: DateTime(2026, 8, 12), localName: 'วันแม่แห่งชาติ', name: "Queen Mother's Birthday / Mother's Day"),
      Holiday(date: DateTime(2026, 10, 13), localName: 'วันนวมินทรมหาราช', name: 'King Bhumibol Adulyadej Memorial Day'),
      Holiday(date: DateTime(2026, 10, 23), localName: 'วันปิยมหาราช', name: 'Chulalongkorn Day'),
      Holiday(date: DateTime(2026, 12, 5), localName: 'วันพ่อแห่งชาติ', name: "King Bhumibol's Birthday / Father's Day"),
      Holiday(date: DateTime(2026, 12, 10), localName: 'วันรัฐธรรมนูญ', name: 'Constitution Day'),
      Holiday(date: DateTime(2026, 12, 31), localName: 'วันสิ้นปี', name: "New Year's Eve"),
    ],
  };

  /// 🚀 ดึงรายการวันหยุดของปีที่ระบุ (เช่น 2026) จาก Cache หรือ API
  Future<List<Holiday>> getHolidays(int year) async {
    // 1. ถ้ามีใน Cache (หรือมีใน Pre-seeded Cache สำหรับทดสอบ) คืนค่าทันที O(1) ไม่ต้องต่อเน็ต
    if (_cacheByYear.containsKey(year) && _cacheByYear[year]!.isNotEmpty) {
      return _cacheByYear[year]!;
    }

    // 2. ถ้ายังไม่มีใน Cache ให้ยิง API ไปที่ Nager.Date
    try {
      final url = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/TH');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        final holidays = data.map((item) => Holiday.fromJson(item as Map<String, dynamic>)).toList();
        
        // บันทึกลง Cache สำหรับครั้งต่อไป
        _cacheByYear[year] = holidays;
        return holidays;
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      // 3. ถ้าไม่มีเน็ตและไม่มีในแคช จะส่ง Exception ให้ UI แสดง SnackBar แจ้งเตือน
      rethrow;
    }
  }

  /// 🔍 ค้นหาวันหยุดของวันที่ระบุจากรายการ (ถ้าไม่มีจะคืนค่า null)
  Holiday? getHolidayForDate(DateTime date, List<Holiday> holidays) {
    for (final h in holidays) {
      if (h.date.year == date.year && h.date.month == date.month && h.date.day == date.day) {
        return h;
      }
    }
    return null;
  }
}
