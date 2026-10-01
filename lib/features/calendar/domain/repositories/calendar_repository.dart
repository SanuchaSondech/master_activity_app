import 'event_repository.dart';
import 'focus_repository.dart';
import 'shelf_repository.dart';

export 'event_repository.dart';
export 'focus_repository.dart';
export 'shelf_repository.dart';

/// 📋 Composite Facade Interface รวมสัญญาของทั้ง 3 Repositories
/// ใช้เป็น Facade ระหว่างกระบวนการ Migration ให้คอมไพล์ผ่านและทำงานร่วมกันได้สมบูรณ์
abstract interface class CalendarRepository implements EventRepository, ShelfRepository, FocusRepository {
  /// 🧹 ล้างแคชในหน่วยความจำ (RAM) ทั้งหมดของปฏิทิน กิจกรรม และไดอารี่
  void clearAllCache();
}
