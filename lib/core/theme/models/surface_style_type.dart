/// 🎨 รูปแบบพื้นผิวและเอฟเฟกต์การเรนเดอร์ (Surface Style Paradigm)
enum SurfaceStyleType {
  cozyStorybook, // ขอบไม้ ผิวกระดาษ สไตล์นิทานอบอุ่น (ค่าเริ่มต้น)
  glassmorphism, // กระจกฝ้าโปร่งแสง มีแสงสะท้อนขอบ และ Backdrop Blur
  neumorphism,   // นูนต่ำ เงานุ่มไฮไลท์ 2 ทิศทาง ไร้ขอบ
  flatMinimal;   // คลีน มินิมอล โมเดิร์น

  static SurfaceStyleType fromString(String? value) {
    return switch (value?.toLowerCase().trim()) {
      'glassmorphism' || 'glass' => SurfaceStyleType.glassmorphism,
      'neumorphism' || 'neu' => SurfaceStyleType.neumorphism,
      'flatminimal' || 'flat' => SurfaceStyleType.flatMinimal,
      _ => SurfaceStyleType.cozyStorybook,
    };
  }
}
