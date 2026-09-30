/// 🔒 ประเภทการปลดล็อก (Unlock Type) สำหรับ Theme Skin และ Color Palette
enum UnlockType {
  free,
  locked,
  achievement;

  static UnlockType fromString(String? value) {
    return switch (value?.toLowerCase().trim()) {
      'free' => UnlockType.free,
      'locked' => UnlockType.locked,
      'achievement' => UnlockType.achievement,
      _ => UnlockType.free, // Fallback ปลอดภัย ป้องกัน Error
    };
  }
}
