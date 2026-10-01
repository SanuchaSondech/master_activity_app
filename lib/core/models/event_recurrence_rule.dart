/// 🔁 ความถี่ในการทำซ้ำของกิจกรรม (Recurrence Frequency)
enum RecurrenceFrequency {
  none,
  daily,
  weekly,
  monthly,
  yearly;

  static RecurrenceFrequency fromString(String? val) {
    if (val == null) return RecurrenceFrequency.none;
    return RecurrenceFrequency.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => RecurrenceFrequency.none,
    );
  }

  String get dbValue => name;
}

/// 🛑 เงื่อนไขการสิ้นสุดของกิจกรรมทำซ้ำ (Recurrence End Type)
enum RecurrenceEndType {
  forever,
  count,
  untilDate;

  static RecurrenceEndType fromString(String? val) {
    if (val == null) return RecurrenceEndType.forever;
    switch (val.toLowerCase()) {
      case 'count':
        return RecurrenceEndType.count;
      case 'until_date':
      case 'untildate':
        return RecurrenceEndType.untilDate;
      case 'forever':
      default:
        return RecurrenceEndType.forever;
    }
  }

  String get dbValue {
    switch (this) {
      case RecurrenceEndType.forever:
        return 'forever';
      case RecurrenceEndType.count:
        return 'count';
      case RecurrenceEndType.untilDate:
        return 'until_date';
    }
  }
}

/// 📜 กติกาและเงื่อนไขการทำซ้ำของกิจกรรม (Event Recurrence Rule)
class EventRecurrenceRule {
  final RecurrenceFrequency frequency;
  final RecurrenceEndType endType;
  final int? count;
  final DateTime? untilDate;

  const EventRecurrenceRule({
    this.frequency = RecurrenceFrequency.none,
    this.endType = RecurrenceEndType.forever,
    this.count,
    this.untilDate,
  });

  /// กติกาเริ่มต้น: ไม่ทำซ้ำ
  factory EventRecurrenceRule.none() => const EventRecurrenceRule(
        frequency: RecurrenceFrequency.none,
        endType: RecurrenceEndType.forever,
      );

  bool get isRecurring => frequency != RecurrenceFrequency.none;

  EventRecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    RecurrenceEndType? endType,
    int? count,
    DateTime? untilDate,
    bool clearUntilDate = false,
  }) {
    return EventRecurrenceRule(
      frequency: frequency ?? this.frequency,
      endType: endType ?? this.endType,
      count: count ?? this.count,
      untilDate: clearUntilDate ? null : (untilDate ?? this.untilDate),
    );
  }

  /// 🏷️ ข้อความฉลากอัจฉริยะ (Smart Label) สไตล์ภาษาไทยที่เป็นธรรมชาติ
  /// คำนวณจาก [baseDate] ของกิจกรรม เช่น "ทุกวันศุกร์", "ทุกวันที่ 2", "ทุก 2 ต.ค."
  String getSmartLabel(DateTime baseDate) {
    switch (frequency) {
      case RecurrenceFrequency.none:
        return 'ไม่ทำซ้ำ';
      case RecurrenceFrequency.daily:
        return 'ทุกวัน';
      case RecurrenceFrequency.weekly:
        final weekdayNames = [
          'จันทร์',
          'อังคาร',
          'พุธ',
          'พฤหัสบดี',
          'ศุกร์',
          'เสาร์',
          'อาทิตย์'
        ];
        return 'ทุกวัน${weekdayNames[baseDate.weekday - 1]}';
      case RecurrenceFrequency.monthly:
        return 'ทุกวันที่ ${baseDate.day}';
      case RecurrenceFrequency.yearly:
        final thaiMonths = [
          'ม.ค.',
          'ก.พ.',
          'มี.ค.',
          'เม.ย.',
          'พ.ค.',
          'มิ.ย.',
          'ก.ค.',
          'ส.ค.',
          'ก.ย.',
          'ต.ค.',
          'พ.ย.',
          'ธ.ค.'
        ];
        return 'ทุก ${baseDate.day} ${thaiMonths[baseDate.month - 1]}';
    }
  }

  /// 🏷️ ข้อความสรุปย่อทั้งหมด (Collapsed Summary Badge)
  /// เช่น "ทุกวันศุกร์ (ตลอดไป)", "ทุกวันที่ 2 (10 ครั้ง)", "ทุกวัน (ถึง 31 ธ.ค. 69)"
  String getCollapsedSummary(DateTime baseDate) {
    if (!isRecurring) return 'ไม่ทำซ้ำ';
    final smart = getSmartLabel(baseDate);

    switch (endType) {
      case RecurrenceEndType.forever:
        return '$smart (ตลอดไป)';
      case RecurrenceEndType.count:
        return '$smart (${count ?? 10} ครั้ง)';
      case RecurrenceEndType.untilDate:
        if (untilDate == null) return '$smart (ตลอดไป)';
        final thaiMonths = [
          'ม.ค.',
          'ก.พ.',
          'มี.ค.',
          'เม.ย.',
          'พ.ค.',
          'มิ.ย.',
          'ก.ค.',
          'ส.ค.',
          'ก.ย.',
          'ต.ค.',
          'พ.ย.',
          'ธ.ค.'
        ];
        final thaiYear = (untilDate!.year + 543) % 100;
        return '$smart (ถึง ${untilDate!.day} ${thaiMonths[untilDate!.month - 1]} $thaiYear)';
    }
  }

  /// แปลงเป็น Map ลง SQLite / Supabase
  Map<String, dynamic> toMap() {
    if (!isRecurring) {
      return {
        'recurrence_type': null,
        'recurrence_end_type': null,
        'recurrence_count': null,
        'recurrence_until': null,
      };
    }

    String? untilStr;
    if (untilDate != null) {
      untilStr =
          '${untilDate!.year.toString().padLeft(4, '0')}-${untilDate!.month.toString().padLeft(2, '0')}-${untilDate!.day.toString().padLeft(2, '0')}';
    }

    return {
      'recurrence_type': frequency.dbValue,
      'recurrence_end_type': endType.dbValue,
      'recurrence_count': endType == RecurrenceEndType.count ? (count ?? 10) : null,
      'recurrence_until': endType == RecurrenceEndType.untilDate ? untilStr : null,
    };
  }

  /// สร้างจาก Map ของ SQLite / Supabase
  factory EventRecurrenceRule.fromMap(Map<String, dynamic> map) {
    final freqStr = map['recurrence_type'] as String?;
    if (freqStr == null || freqStr.isEmpty) {
      return EventRecurrenceRule.none();
    }

    final freq = RecurrenceFrequency.fromString(freqStr);
    if (freq == RecurrenceFrequency.none) {
      return EventRecurrenceRule.none();
    }

    final endStr = map['recurrence_end_type'] as String?;
    final endType = RecurrenceEndType.fromString(endStr);

    final countVal = map['recurrence_count'];
    final int? count = countVal is num ? countVal.toInt() : (int.tryParse(countVal?.toString() ?? ''));

    DateTime? untilDate;
    final untilStr = map['recurrence_until'];
    if (untilStr is String && untilStr.isNotEmpty) {
      untilDate = DateTime.tryParse(untilStr);
    } else if (untilStr is DateTime) {
      untilDate = untilStr;
    }

    return EventRecurrenceRule(
      frequency: freq,
      endType: endType,
      count: count,
      untilDate: untilDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventRecurrenceRule &&
          runtimeType == other.runtimeType &&
          frequency == other.frequency &&
          endType == other.endType &&
          count == other.count &&
          untilDate == other.untilDate;

  @override
  int get hashCode =>
      frequency.hashCode ^ endType.hashCode ^ count.hashCode ^ untilDate.hashCode;
}
