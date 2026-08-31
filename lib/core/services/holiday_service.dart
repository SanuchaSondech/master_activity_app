import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';
import '../utils/calendar_matrix_helper.dart';

/// 🌐 เซอร์วิสจัดการวันหยุดนักขัตฤกษ์ (Online API + Pre-seeded In-Memory Cache + O(1) Map Lookup)
class HolidayService {
  // Singleton Pattern
  static final HolidayService instance = HolidayService._internal();
  HolidayService._internal();

  // In-Memory Cache แยกตามปี (O(1) Lookup)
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

  // 🚀 Fast Map Cache: DateHash -> Holiday เพื่อการค้นหาแบบ O(1) เวลาเรนเดอร์ 42 ช่อง
  final Map<int, Map<int, Holiday>> _holidayMapByYear = {};

  /// 🚀 ดึงรายการวันหยุดของปีที่ระบุ (เช่น 2026) จาก Cache หรือ API
  Future<List<Holiday>> getHolidays(int year) async {
    if (_cacheByYear.containsKey(year) && _cacheByYear[year]!.isNotEmpty) {
      return _cacheByYear[year]!;
    }

    try {
      final url = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/TH');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        final holidays = data.map((item) => Holiday.fromJson(item as Map<String, dynamic>)).toList();
        
        _cacheByYear[year] = holidays;
        _holidayMapByYear.remove(year); // invalidate map cache
        return holidays;
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// ⚡ ดึง `Map<int, Holiday>` สำหรับการเข้าถึง O(1)
  Map<int, Holiday> getHolidayHashMap(int year, List<Holiday> holidays) {
    return _holidayMapByYear.putIfAbsent(year, () {
      final map = <int, Holiday>{};
      for (final h in holidays) {
        map[CalendarMatrixHelper.toDateHash(h.date)] = h;
      }
      return map;
    });
  }

  /// 🔍 ค้นหาวันหยุดของวันที่ระบุจากรายการ (O(1) หรือ fallback)
  Holiday? getHolidayForDate(DateTime date, List<Holiday> holidays) {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    final map = getHolidayHashMap(date.year, holidays);
    return map[hash];
  }
}
