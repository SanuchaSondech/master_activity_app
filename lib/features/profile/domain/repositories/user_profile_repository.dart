import '../entities/user_profile.dart';

/// 🏛️ ส่วนติดต่อคลังข้อมูลโปรไฟล์ผู้ใช้ (Clean Architecture Domain Repository)
abstract class UserProfileRepository {
  /// ดึงข้อมูลโปรไฟล์ผู้ใช้ (Offline-First: แคชในหน่วยความจำ -> SQLite -> Cloud Sync)
  Future<UserProfile?> getProfile(String userId);

  /// บันทึกหรืออัปเดตข้อมูลโปรไฟล์ผู้ใช้
  Future<void> saveProfile(UserProfile profile);

  /// อัปเดตรายการเหรียญรางวัลที่ปลดล็อก พร้อมสะสมค่า EXP และปรับระดับเลเวล
  /// คืนค่า UserProfile ล่าสุดหลังการอัปเกรด
  Future<UserProfile> unlockAchievements({
    required String userId,
    required List<String> newlyUnlockedIds,
    required int addedExp,
  });

  /// สตรีมการเปลี่ยนแปลงข้อมูลโปรไฟล์
  Stream<UserProfile> watchProfile(String userId);

  /// ล้างแคชในหน่วยความจำ (RAM) เมื่อออกจากระบบหรือเปลี่ยนผู้ใช้
  void clearCache();
}
