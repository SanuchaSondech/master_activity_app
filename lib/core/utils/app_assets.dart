/// คลาสรวม Path ค่าคงที่ของไฟล์รูปภาพและไอคอน SVG ทั้งหมดในโปรเจกต์
/// จัดโครงสร้างแบบลำดับชั้น (Hierarchical Namespaces) แยกกลุ่มชัดเจน เช่น:
/// - `AppAssets.pin.classic`
/// - `AppAssets.pin.round`
/// - `AppAssets.calendar.desk`
/// - `AppAssets.sticker.coffee`
/// - `AppAssets.marker.holidayStop`
/// - `AppAssets.shelf.wood`
///
/// ช่วยให้อ่านง่าย ค้นหาง่าย และพิมพ์ Auto-complete ใน IDE ได้สะดวกมาก
class AppAssets {
  AppAssets._();

  /// 🪵 ชั้นวางของและเชือกแขวน (Shelf & Hanging Rope)
  static const shelf = ShelfAssets();

  /// 📅 ปฏิทินและสไตล์ปฏิทิน (Calendars)
  static const calendar = CalendarAssets();

  /// 🪵 ขาตั้งปฏิทินจิ๋ว (Mini Stands)
  static const stand = StandAssets();

  /// 📌 หมุดและตัวยึดทางกายภาพ (Physical Markers)
  static const marker = MarkerAssets();

  /// 📍 หมุดปักโฟกัสแคนวาส (Focus Canvas Pins)
  static const pin = PinAssets();

  /// ✨ สติ๊กเกอร์โฟกัสแคนวาส (Focus Canvas Stickers)
  static const sticker = StickerAssets();

  /// 🎨 ไอคอนและโลโก้ทั่วไป (Icons & Logos)
  static const icon = IconAssets();

  /// 🪵 AppBar ขอนไม้และส่วนประกอบ (Rustic Log AppBar & Mascot)
  static const appBar = AppBarAssets();

  // ==========================================
  // 🔄 Const Aliases for const contexts (เช่น Enum constructors)
  // ==========================================
  static const String basic1Svg = CalendarAssets.basic1Const;
  static const String basic2Svg = CalendarAssets.basic2Const;
  static const String wooden1Svg = StandAssets.wooden1Const;
  static const String shelfSvg = ShelfAssets.woodConst;
  static const String hangingRopeSvg = ShelfAssets.hangingRopeConst;
  static const String calendarDeskSvg = CalendarAssets.deskConst;
  static const String calendarWallSvg = CalendarAssets.wallConst;
  static const String catLogoSvg = IconAssets.catLogoConst;
  static const String paperclipSvg = MarkerAssets.paperclipConst;
  static const String pinSvg = MarkerAssets.pinConst;
  static const String nailSvg = MarkerAssets.nailConst;
  static const String holidayStopSvg = MarkerAssets.holidayStopConst;
  static const String pinClassicSvg = PinAssets.classicConst;
  static const String pinRoundSvg = PinAssets.roundConst;
  static const String pinPaperclipSvg = PinAssets.paperclipConst;
  static const String pinStarSvg = PinAssets.starConst;
  static const String pinHeartSvg = PinAssets.heartConst;
  static const String pinWoodenSvg = PinAssets.woodenConst;
  static const String stickerCoffeeSvg = StickerAssets.coffeeConst;
  static const String stickerPlantSvg = StickerAssets.plantConst;
  static const String stickerSparkleSvg = StickerAssets.sparkleConst;
  static const String stickerHeartSvg = StickerAssets.heartConst;
  static const String stickerWashiSvg = StickerAssets.washiConst;
  static const String stickerCatSvg = StickerAssets.catConst;
  static const String stickerCameraSvg = StickerAssets.cameraConst;
}

/// 🪵 กลุ่มกราฟิกชั้นวางและเชือกแขวน
class ShelfAssets {
  const ShelfAssets();

  static const String woodConst = 'assets/svg/shelf/shelf.svg';
  static const String hangingRopeConst = 'assets/svg/shelf/hanging_rope.svg';
  static const String longSleepingCatConst = 'assets/svg/shelf/long_sleeping_cat.svg';

  String get wood => woodConst;
  String get hangingRope => hangingRopeConst;
  String get longSleepingCat => longSleepingCatConst;
}

/// 📅 กลุ่มปฏิทิน
class CalendarAssets {
  const CalendarAssets();

  static const String deskConst = 'assets/svg/icons/calendar_desk.svg';
  static const String wallConst = 'assets/svg/icons/calendar_wall.svg';
  static const String basic1Const = 'assets/svg/icons/mini_calendar/basic1.svg';
  static const String basic2Const = 'assets/svg/icons/mini_calendar/basic2.svg';

  String get desk => deskConst;
  String get wall => wallConst;
  String get basic1 => basic1Const;
  String get basic2 => basic2Const;
}

/// 🪵 กลุ่มขาตั้งปฏิทิน
class StandAssets {
  const StandAssets();

  static const String wooden1Const = 'assets/svg/icons/mini_stand/wooden1.svg';

  String get wooden1 => wooden1Const;
}

/// 📌 กลุ่มหมุดและตัวยึดทางกายภาพ
class MarkerAssets {
  const MarkerAssets();

  static const String paperclipConst = 'assets/svg/markers/paperclip.svg';
  static const String pinConst = 'assets/svg/markers/pin.svg';
  static const String nailConst = 'assets/svg/markers/nail.svg';
  static const String holidayStopConst = 'assets/svg/markers/holiday_stop.svg';

  String get paperclip => paperclipConst;
  String get pin => pinConst;
  String get nail => nailConst;
  String get holidayStop => holidayStopConst;
}

/// 📍 กลุ่มหมุดตกแต่งสำหรับ Focus Canvas
class PinAssets {
  const PinAssets();

  static const String classicConst = 'assets/svg/pins/pin_classic.svg';
  static const String roundConst = 'assets/svg/pins/pin_round.svg';
  static const String paperclipConst = 'assets/svg/pins/pin_paperclip.svg';
  static const String starConst = 'assets/svg/pins/pin_star.svg';
  static const String heartConst = 'assets/svg/pins/pin_heart.svg';
  static const String woodenConst = 'assets/svg/pins/pin_wooden.svg';

  String get classic => classicConst;
  String get round => roundConst;
  String get paperclip => paperclipConst;
  String get star => starConst;
  String get heart => heartConst;
  String get wooden => woodenConst;
}

/// ✨ กลุ่มสติ๊กเกอร์ตกแต่งสำหรับ Focus Canvas
class StickerAssets {
  const StickerAssets();

  static const String sunConst = 'assets/svg/stickers/sticker_sun.svg';
  static const String bearConst = 'assets/svg/stickers/sticker_bear.svg';
  static const String coffeeConst = 'assets/svg/stickers/sticker_coffee.svg';
  static const String plantConst = 'assets/svg/stickers/sticker_plant.svg';
  static const String sparkleConst = 'assets/svg/stickers/sticker_sparkle.svg';
  static const String heartConst = 'assets/svg/stickers/sticker_heart.svg';
  static const String washiConst = 'assets/svg/stickers/sticker_washi.svg';
  static const String catConst = 'assets/svg/stickers/sticker_cat.svg';
  static const String cameraConst = 'assets/svg/stickers/sticker_camera.svg';

  String get sun => sunConst;
  String get bear => bearConst;
  String get coffee => coffeeConst;
  String get plant => plantConst;
  String get sparkle => sparkleConst;
  String get heart => heartConst;
  String get washi => washiConst;
  String get cat => catConst;
  String get camera => cameraConst;
}

/// 🎨 กลุ่มไอคอนและโลโก้
class IconAssets {
  const IconAssets();

  static const String catLogoConst = 'assets/svg/icons/cat_logo.svg';
  static const String trashBinBodyConst = 'assets/svg/icons/trash_bin/trash_bin_body.svg';
  static const String trashBinLidConst = 'assets/svg/icons/trash_bin/trash_bin_lid.svg';

  String get catLogo => catLogoConst;
  String get trashBinBody => trashBinBodyConst;
  String get trashBinLid => trashBinLidConst;
}

/// 🪵 กลุ่ม AppBar ขอนไม้และมาสคอต
class AppBarAssets {
  const AppBarAssets();

  static const String sleepingCatConst = 'assets/svg/appbar/appbar_sleeping_cat.svg';
  static const String ivyBranchConst = 'assets/svg/appbar/appbar_ivy_branch.svg';
  static const String woodGrainConst = 'assets/svg/appbar/appbar_wood_grain.svg';

  String get sleepingCat => sleepingCatConst;
  String get ivyBranch => ivyBranchConst;
  String get woodGrain => woodGrainConst;
}
