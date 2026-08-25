/// 📦 คลาสเก็บข้อมูลของแต่ละช่องใน Matrix (i, j)
class CalendarDayCell {
  final DateTime date;        // วันที่จริง (YYYY-MM-DD)
  final bool isCurrentMonth;  // เป็นวันของเดือนที่กำลังโฟกัสอยู่หรือไม่ (ถ้าไม่ใช่จะเป็นวันเดือนก่อน/ถัดไปสีจาง)
  final int row;              // แถวที่ 0 - 5 (i)
  final int col;              // คอลัมน์ที่ 0 - 6 (j: 0=อาทิตย์, 1=จันทร์, ..., 6=เสาร์)

  const CalendarDayCell({
    required this.date,
    required this.isCurrentMonth,
    required this.row,
    required this.col,
  });

  /// เช็คว่าเป็นวันเดียวกันหรือไม่ (ตัดเวลาออก)
  bool isSameDay(DateTime other) {
    return date.year == other.year && date.month == other.month && date.day == other.day;
  }
}

/// 📐 Helper คำนวณตาราง Matrix ปฏิทิน 7 คอลัมน์ x 6 แถว (42 ช่องเสมอ)
class CalendarMatrixHelper {
  /// 🧮 คำนวณ 42 ช่องสำหรับเดือนที่กำหนด (Time Complexity: O(1))
  static List<CalendarDayCell> generateMonthMatrix(DateTime month) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    
    // แปลงวันในสัปดาห์ของ Dart (1=จันทร์..7=อาทิตย์) ให้เป็น Sunday-based (0=อาทิตย์..6=เสาร์)
    final int firstWeekday = firstDayOfMonth.weekday % 7;

    // หาวันที่เริ่มต้นของช่องแรกสุด (row=0, col=0)
    final DateTime startDate = DateTime(
      firstDayOfMonth.year,
      firstDayOfMonth.month,
      firstDayOfMonth.day - firstWeekday,
    );

    final List<CalendarDayCell> cells = [];

    // วนลูปสร้าง 42 ช่องคงที่เสมอ (6 แถว x 7 คอลัมน์)
    for (int i = 0; i < 42; i++) {
      final cellDate = DateTime(startDate.year, startDate.month, startDate.day + i);
      final bool isCurrentMonth = (cellDate.month == month.month);
      final int row = i ~/ 7;
      final int col = i % 7;

      cells.add(
        CalendarDayCell(
          date: cellDate,
          isCurrentMonth: isCurrentMonth,
          row: row,
          col: col,
        ),
      );
    }

    return cells;
  }

  /// 🇹🇭 รายชื่อเดือนภาษาไทย
  static const List<String> thaiMonths = [
    'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
    'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม',
  ];

  /// 🇹🇭 ตัวย่อวันในสัปดาห์ (อา - ส)
  static const List<String> thaiWeekdaysShort = [
    'อา', 'จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส',
  ];

  /// 🇹🇭 จัดรูปแบบแสดงผลเดือนและปี พ.ศ. (เช่น "สิงหาคม 2569")
  static String formatThaiMonthYear(DateTime date) {
    final String monthName = thaiMonths[date.month - 1];
    final int thaiYear = date.year + 543; // แปลง ค.ศ. เป็น พ.ศ.
    return '$monthName $thaiYear';
  }
}
