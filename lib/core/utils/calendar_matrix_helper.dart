/// 📦 คลาสเก็บข้อมูลของแต่ละช่องใน Matrix (i, j)
class CalendarDayCell {
  final DateTime date;        // วันที่จริง (YYYY-MM-DD)
  final bool isCurrentMonth;  // เป็นวันของเดือนที่กำลังโฟกัสอยู่หรือไม่ (ถ้าไม่ใช่จะเป็นวันเดือนก่อน/ถัดไปสีจาง)
  final int row;              // แถวที่ 0 - 5 (i)
  final int col;              // คอลัมน์ที่ 0 - 6 (j: 0=อาทิตย์, 1=จันทร์, ..., 6=เสาร์)
  final int dateHash;         // 🚀 Fast Integer Key (year * 10000 + month * 100 + day) สำหรับ O(1) Hash Lookup

  const CalendarDayCell({
    required this.date,
    required this.isCurrentMonth,
    required this.row,
    required this.col,
    required this.dateHash,
  });

  /// เช็คว่าเป็นวันเดียวกันหรือไม่ (ตัดเวลาออก) - O(1) Integer Comparison
  @pragma('vm:prefer-inline')
  bool isSameDay(DateTime other) {
    return dateHash == (other.year * 10000 + other.month * 100 + other.day);
  }
}

/// 📐 Helper คำนวณตาราง Matrix ปฏิทิน 7 คอลัมน์ x 6 แถว (42 ช่องเสมอ)
/// 🚀 ออปติไมซ์ Big-O = O(1) และลด RAM Churn ด้วย In-Memory LRU Matrix Cache
class CalendarMatrixHelper {
  // ⚡ แคชตาราง 42 ช่องแยกตามเดือน (Key: year * 100 + month) เพื่อความเร็ว O(1) และลด RAM Garbage Collection
  static final Map<int, List<CalendarDayCell>> _matrixCache = {};

  /// 🧮 ดึงหรือคำนวณ 42 ช่องสำหรับเดือนที่กำหนด (Time Complexity: O(1) Cached)
  static List<CalendarDayCell> generateMonthMatrix(DateTime month) {
    final int monthKey = month.year * 100 + month.month;

    // 1. ถ้ามีใน Cache คืนค่าทันที O(1) ไม่สร้าง Object ซ้ำซ้อน
    final cached = _matrixCache[monthKey];
    if (cached != null) return cached;

    // 2. คำนวณครั้งแรกเมื่อเปิดเดือนใหม่
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final int firstWeekday = firstDayOfMonth.weekday % 7;

    final DateTime startDate = DateTime(
      firstDayOfMonth.year,
      firstDayOfMonth.month,
      firstDayOfMonth.day - firstWeekday,
    );

    final List<CalendarDayCell> cells = List<CalendarDayCell>.generate(42, (i) {
      final cellDate = DateTime(startDate.year, startDate.month, startDate.day + i);
      final bool isCurrentMonth = (cellDate.month == month.month);
      final int row = i ~/ 7;
      final int col = i % 7;
      final int dateHash = cellDate.year * 10000 + cellDate.month * 100 + cellDate.day;

      return CalendarDayCell(
        date: cellDate,
        isCurrentMonth: isCurrentMonth,
        row: row,
        col: col,
        dateHash: dateHash,
      );
    }, growable: false);

    // เก็บลงแคช (จำกัดขนาดแคชไม่เกิน 24 เดือนเพื่อคุม RAM ให้ต่ำมาก)
    if (_matrixCache.length >= 24) {
      _matrixCache.remove(_matrixCache.keys.first);
    }
    _matrixCache[monthKey] = cells;

    return cells;
  }

  /// 🇹🇭 รายชื่อเดือนภาษาไทย
  static const List<String> thaiMonths = [
    'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
    'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม',
  ];

  /// 🇹🇭 ตัวย่อเดือนภาษาไทย
  static const List<String> thaiMonthsShort = [
    'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
    'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
  ];

  /// 🇹🇭 ตัวย่อวันในสัปดาห์ (อา - ส)
  static const List<String> thaiWeekdaysShort = [
    'อา', 'จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส',
  ];

  /// 🇹🇭 จัดรูปแบบแสดงผลเดือนและปี พ.ศ. (เช่น "สิงหาคม 2569")
  static String formatThaiMonthYear(DateTime date) {
    final String monthName = thaiMonths[date.month - 1];
    final int thaiYear = date.year + 543;
    return '$monthName $thaiYear';
  }

  /// 🇹🇭 จัดรูปแบบแสดงผลวันและเดือนย่อ พ.ศ. (เช่น "1 ก.ย. 2569")
  static String formatThaiShortDate(DateTime date) {
    final String monthShort = thaiMonthsShort[date.month - 1];
    final int thaiYear = date.year + 543;
    return '${date.day} $monthShort $thaiYear';
  }

  /// 🚀 Helper สร้าง Integer Date Hash (YYYYMMDD) สำหรับเปรียบเทียบวันใน O(1)
  @pragma('vm:prefer-inline')
  static int toDateHash(DateTime date) {
    return date.year * 10000 + date.month * 100 + date.day;
  }
}
