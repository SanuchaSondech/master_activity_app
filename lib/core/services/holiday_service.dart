import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';
import '../utils/calendar_matrix_helper.dart';

/// 🌐 เซอร์วิสจัดการวันหยุดนักขัตฤกษ์ (Online API + Pre-seeded Offline Cache + O(1) Map Lookup)
class HolidayService {
  // Singleton Pattern
  static final HolidayService instance = HolidayService._internal();
  HolidayService._internal() {
    _initPreSeededHolidays();
  }

  // In-Memory Cache แยกตามปี
  final Map<int, List<Holiday>> _cacheByYear = {};

  // 🚀 Fast Map Cache: Year -> (DateHash -> Holiday)
  final Map<int, Map<int, Holiday>> _holidayMapByYear = {};

  void _initPreSeededHolidays() {
    // 📌 ปี 2025
    _cacheByYear[2025] = [
      Holiday(date: DateTime(2025, 1, 1), localName: 'วันขึ้นปีใหม่', name: "New Year's Day"),
      Holiday(date: DateTime(2025, 2, 12), localName: 'วันมาฆบูชา', name: 'Makha Bucha Day'),
      Holiday(date: DateTime(2025, 4, 6), localName: 'วันจักรี', name: 'Chakri Memorial Day'),
      Holiday(date: DateTime(2025, 4, 13), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2025, 4, 14), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2025, 4, 15), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2025, 5, 1), localName: 'วันแรงงานแห่งชาติ', name: 'National Labour Day'),
      Holiday(date: DateTime(2025, 5, 4), localName: 'วันฉัตรมงคล', name: 'Coronation Day'),
      Holiday(date: DateTime(2025, 5, 11), localName: 'วันวิสาขบูชา', name: 'Visakha Bucha Day'),
      Holiday(date: DateTime(2025, 7, 10), localName: 'วันอาสาฬหบูชา', name: 'Asanha Bucha Day'),
      Holiday(date: DateTime(2025, 7, 11), localName: 'วันเข้าพรรษา', name: 'Buddhist Lent Day'),
      Holiday(date: DateTime(2025, 7, 28), localName: 'วันเฉลิมพระชนมพรรษา ร.10', name: "King's Birthday"),
      Holiday(date: DateTime(2025, 8, 12), localName: 'วันแม่แห่งชาติ', name: "Queen Mother's Birthday / Mother's Day"),
      Holiday(date: DateTime(2025, 10, 13), localName: 'วันนวมินทรมหาราช', name: 'King Bhumibol Adulyadej Memorial Day'),
      Holiday(date: DateTime(2025, 10, 23), localName: 'วันปิยมหาราช', name: 'Chulalongkorn Day'),
      Holiday(date: DateTime(2025, 12, 5), localName: 'วันพ่อแห่งชาติ', name: "King Bhumibol's Birthday / Father's Day"),
      Holiday(date: DateTime(2025, 12, 10), localName: 'วันรัฐธรรมนูญ', name: 'Constitution Day'),
      Holiday(date: DateTime(2025, 12, 31), localName: 'วันสิ้นปี', name: "New Year's Eve"),
    ];

    // 📌 ปี 2026
    _cacheByYear[2026] = [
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
    ];

    // 📌 ปี 2027
    _cacheByYear[2027] = [
      Holiday(date: DateTime(2027, 1, 1), localName: 'วันขึ้นปีใหม่', name: "New Year's Day"),
      Holiday(date: DateTime(2027, 2, 21), localName: 'วันมาฆบูชา', name: 'Makha Bucha Day'),
      Holiday(date: DateTime(2027, 4, 6), localName: 'วันจักรี', name: 'Chakri Memorial Day'),
      Holiday(date: DateTime(2027, 4, 13), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2027, 4, 14), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2027, 4, 15), localName: 'วันสงกรานต์', name: 'Songkran Festival'),
      Holiday(date: DateTime(2027, 5, 1), localName: 'วันแรงงานแห่งชาติ', name: 'National Labour Day'),
      Holiday(date: DateTime(2027, 5, 4), localName: 'วันฉัตรมงคล', name: 'Coronation Day'),
      Holiday(date: DateTime(2027, 5, 20), localName: 'วันวิสาขบูชา', name: 'Visakha Bucha Day'),
      Holiday(date: DateTime(2027, 7, 18), localName: 'วันอาสาฬหบูชา', name: 'Asanha Bucha Day'),
      Holiday(date: DateTime(2027, 7, 19), localName: 'วันเข้าพรรษา', name: 'Buddhist Lent Day'),
      Holiday(date: DateTime(2027, 7, 28), localName: 'วันเฉลิมพระชนมพรรษา ร.10', name: "King's Birthday"),
      Holiday(date: DateTime(2027, 8, 12), localName: 'วันแม่แห่งชาติ', name: "Queen Mother's Birthday / Mother's Day"),
      Holiday(date: DateTime(2027, 10, 13), localName: 'วันนวมินทรมหาราช', name: 'King Bhumibol Adulyadej Memorial Day'),
      Holiday(date: DateTime(2027, 10, 23), localName: 'วันปิยมหาราช', name: 'Chulalongkorn Day'),
      Holiday(date: DateTime(2027, 12, 5), localName: 'วันพ่อแห่งชาติ', name: "King Bhumibol's Birthday / Father's Day"),
      Holiday(date: DateTime(2027, 12, 10), localName: 'วันรัฐธรรมนูญ', name: 'Constitution Day'),
      Holiday(date: DateTime(2027, 12, 31), localName: 'วันสิ้นปี', name: "New Year's Eve"),
    ];

    // สร้าง Map Cache เริ่มต้น
    for (final entry in _cacheByYear.entries) {
      final map = <int, Holiday>{};
      for (final h in entry.value) {
        map[CalendarMatrixHelper.toDateHash(h.date)] = h;
      }
      _holidayMapByYear[entry.key] = map;
    }
  }

  /// 🚀 ดึงรายการวันหยุดของปีที่ระบุ จาก Cache หรือ API
  Future<List<Holiday>> getHolidays(int year) async {
    if (_cacheByYear.containsKey(year) && _cacheByYear[year]!.isNotEmpty) {
      return _cacheByYear[year]!;
    }

    try {
      final url = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/TH');
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        final holidays = data.map((item) => Holiday.fromJson(item as Map<String, dynamic>)).toList();
        
        _cacheByYear[year] = holidays;
        final map = <int, Holiday>{};
        for (final h in holidays) {
          map[CalendarMatrixHelper.toDateHash(h.date)] = h;
        }
        _holidayMapByYear[year] = map;
        return holidays;
      } else {
        return _cacheByYear[year] ?? const [];
      }
    } catch (e) {
      return _cacheByYear[year] ?? const [];
    }
  }

  /// ⚡ ดึง `Map<int, Holiday>` สำหรับการเข้าถึง O(1)
  Map<int, Holiday> getHolidayHashMap(int year, [List<Holiday>? holidays]) {
    final existing = _holidayMapByYear[year];
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final list = (holidays != null && holidays.isNotEmpty)
        ? holidays
        : (_cacheByYear[year] ?? const []);

    final map = <int, Holiday>{};
    for (final h in list) {
      map[CalendarMatrixHelper.toDateHash(h.date)] = h;
    }
    if (map.isNotEmpty) {
      _holidayMapByYear[year] = map;
    }
    return map;
  }

  /// 🔍 ค้นหาวันหยุดของวันที่ระบุจากรายการ (O(1) Hash Map)
  Holiday? getHolidayForDate(DateTime date, [List<Holiday>? holidays]) {
    final int hash = CalendarMatrixHelper.toDateHash(date);
    final map = getHolidayHashMap(date.year, holidays);
    if (map.containsKey(hash)) {
      return map[hash];
    }

    // Fallback: ตรวจสอบจาก _cacheByYear หากมี
    final fallbackList = _cacheByYear[date.year];
    if (fallbackList != null) {
      for (final h in fallbackList) {
        if (h.date.year == date.year && h.date.month == date.month && h.date.day == date.day) {
          return h;
        }
      }
    }
    return null;
  }
}

/// 🌐 Provider สำหรับส่งต่อ HolidayService ผ่าน Riverpod Dependency Injection
final holidayServiceProvider = Provider<HolidayService>((ref) => HolidayService.instance);
