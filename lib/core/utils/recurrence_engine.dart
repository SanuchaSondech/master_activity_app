import '../models/calendar_event_model.dart';
import '../models/event_recurrence_rule.dart';

/// ⚙️ เครื่องมือคำนวณและคลี่กิจกรรมที่เกิดขึ้นซ้ำ (Recurrence Engine)
/// จัดการ Virtual Occurrences ในระดับ 0ms RAM Cache อย่างแม่นยำ
class RecurrenceEngine {
  /// 🧮 คำนวณวันทั้งหมดที่กิจกรรมเกิดขึ้นในช่วง [rangeStart] ถึง [rangeEnd] (Inclusive)
  static List<DateTime> generateOccurrences({
    required DateTime startDate,
    required EventRecurrenceRule rule,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (!rule.isRecurring) {
      if (!startDate.isBefore(rangeStart) && !startDate.isAfter(rangeEnd)) {
        return [DateTime(startDate.year, startDate.month, startDate.day)];
      }
      return [];
    }

    final List<DateTime> result = [];
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final rStart = DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
    final rEnd = DateTime(rangeEnd.year, rangeEnd.month, rangeEnd.day);

    DateTime current = startDay;
    int occurrenceIndex = 0;

    while (true) {
      // ตรวจสอบเงื่อนไขสิ้นสุดแบบจำนวนครั้ง (Count)
      if (rule.endType == RecurrenceEndType.count && rule.count != null) {
        if (occurrenceIndex >= rule.count!) break;
      }

      // ตรวจสอบเงื่อนไขสิ้นสุดแบบระบุวันที่ (UntilDate)
      if (rule.endType == RecurrenceEndType.untilDate && rule.untilDate != null) {
        final untilDay = DateTime(
          rule.untilDate!.year,
          rule.untilDate!.month,
          rule.untilDate!.day,
        );
        if (current.isAfter(untilDay)) break;
      }

      // หากวันที่ปัจจุบันเลยช่วง rangeEnd ไปแล้ว สำหรับความถี่ที่เรียงตามเวลา สามารถหยุดลูปได้
      if (current.isAfter(rEnd)) break;

      // หากอยู่ในช่วงที่ต้องการ ให้เก็บลงรายการ
      if (!current.isBefore(rStart)) {
        result.add(current);
      }

      occurrenceIndex++;

      // ก้าวไปสู่วันถัดไปตามความถี่
      switch (rule.frequency) {
        case RecurrenceFrequency.daily:
          current = current.add(const Duration(days: 1));
          break;

        case RecurrenceFrequency.weekly:
          current = current.add(const Duration(days: 7));
          break;

        case RecurrenceFrequency.monthly:
          // รักษาเลขวันเดิม หรือวันสุดท้ายของเดือนกรณีเดือนสั้นกว่า
          final nextMonthDate = _addMonthsClamped(startDay, occurrenceIndex);
          current = nextMonthDate;
          break;

        case RecurrenceFrequency.yearly:
          final nextYear = startDay.year + occurrenceIndex;
          // จัดการ 29 ก.พ. ในปีที่ไม่ใช่อธิกสุรทิน (Leap Year)
          final isLeapOrigin = startDay.month == 2 && startDay.day == 29;
          final isLeapTarget = _isLeapYear(nextYear);
          final day = (isLeapOrigin && !isLeapTarget) ? 28 : startDay.day;
          current = DateTime(nextYear, startDay.month, day);
          break;

        case RecurrenceFrequency.none:
          return result;
      }
    }

    return result;
  }

  /// 🌟 สร้าง Virtual Event สำหรับแสดงผลบนปฏิทินใน RAM (0ms)
  /// ใช้ Synthetic ID `${master.id}#${dateStr}` เพื่อป้องกัน Duplicate Key ใน Flutter
  static CalendarEvent createVirtualOccurrence(
    CalendarEvent master,
    DateTime targetDate, {
    bool isCompleted = false,
  }) {
    final dateStr =
        '${targetDate.year.toString().padLeft(4, '0')}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
    return master.copyWith(
      id: '${master.id}#$dateStr',
      masterEventId: master.id,
      date: targetDate,
      isCompleted: isCompleted,
    );
  }

  /// เพิ่มจำนวนเดือนโดยตรึงเลขวันไม่ให้เกินวันสุดท้ายของเดือน (Clamped Day)
  static DateTime _addMonthsClamped(DateTime base, int monthsToAdd) {
    int totalMonths = (base.year * 12 + (base.month - 1)) + monthsToAdd;
    int targetYear = totalMonths ~/ 12;
    int targetMonth = (totalMonths % 12) + 1;

    int daysInTargetMonth = _daysInMonth(targetYear, targetMonth);
    int targetDay = base.day > daysInTargetMonth ? daysInTargetMonth : base.day;

    return DateTime(targetYear, targetMonth, targetDay);
  }

  static int _daysInMonth(int year, int month) {
    if (month == 2) {
      return _isLeapYear(year) ? 29 : 28;
    }
    const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return days[month - 1];
  }

  static bool _isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }
}
