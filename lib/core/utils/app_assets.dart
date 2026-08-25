/// คลาสรวม Path ค่าคงที่ของไฟล์รูปภาพและไอคอน SVG ทั้งหมดในโปรเจกต์
/// ช่วยลดปัญหาพิมพ์ชื่อไฟล์ผิด (Typo) และเปลี่ยนชื่อไฟล์ได้จากจุดเดียว
class AppAssets {
  AppAssets._();

  // --- ชั้นวางของและเชือกแขวน (Shelf & Hanging Rope) ---
  /// กราฟิกชั้นวางไม้ SVG
  static const String shelfSvg = 'assets/svg/shelf.svg';
  /// กราฟิกเชือกแขวนปฏิทิน SVG
  static const String hangingRopeSvg = 'assets/svg/hanging_rope.svg';

  // --- ไอคอนและปฏิทิน (Icons & Calendars) ---
  /// ไอคอนปฏิทินตั้งโต๊ะ
  static const String calendarDeskSvg = 'assets/svg/icons/calendar_desk.svg';
  /// ไอคอนปฏิทินแขวนผนัง
  static const String calendarWallSvg = 'assets/svg/icons/calendar_wall.svg';
  /// โลโก้แอปรูปแมว
  static const String catLogoSvg = 'assets/svg/icons/cat_logo.svg';

  // --- ปฏิทินจิ๋ว (Mini Calendar) ---
  /// ปฏิทินจิ๋วแบบที่ 1 (สีส้ม/ห่วงสปริง) SVG
  static const String basic1Svg = 'assets/svg/icons/mini_calendar/basic1.svg';
  /// ปฏิทินจิ๋วแบบที่ 2 (สีเขียว/รูแขวน) SVG
  static const String basic2Svg = 'assets/svg/icons/mini_calendar/basic2.svg';

  // --- ขาตั้งปฏิทินจิ๋ว (Mini Stand) ---
  /// ขาตั้งไม้แบบที่ 1 SVG
  static const String wooden1Svg = 'assets/svg/icons/mini_stand/wooden1.svg';

  // --- หมุดและตัวหนีบ (Physical Markers) ---
  /// ไอคอนคลิปหนีบกระดาษ
  static const String paperclipSvg = 'assets/svg/markers/paperclip.svg';
  /// ไอคอนหมุดปักกระดาษ
  static const String pinSvg = 'assets/svg/markers/pin.svg';
  /// ไอคอนตะปูยึด
  static const String nailSvg = 'assets/svg/markers/nail.svg';
  /// ป้ายหยุดจราจรน่ารักสำหรับวันหยุดนักขัตฤกษ์
  static const String holidayStopSvg = 'assets/svg/markers/holiday_stop.svg';
}
