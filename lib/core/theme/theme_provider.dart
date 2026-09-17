import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'castle_theme.dart';

/// StateNotifier สำหรับจัดการธีมบรรยากาศที่ถูกเลือกในปัจจุบัน (Terracotta, Sage, Sky-Blue ฯลฯ)
class AtmosphereThemeNotifier extends StateNotifier<AppAtmosphereTheme> {
  AtmosphereThemeNotifier() : super(CastleAtmosphereTheme.terracotta);

  /// เปลี่ยนธีมตาม AppAtmosphereTheme instance
  void setTheme(AppAtmosphereTheme theme) {
    state = theme;
  }

  /// เปลี่ยนธีมตามคีย์ เช่น 'terracotta', 'sage', 'sky-blue'
  void setThemeByKey(String key) {
    state = CastleAtmosphereTheme.fromKey(key);
  }
}

/// Provider สำหรับเรียกดูและสลับธีมบรรยากาศทั่วทั้งแอปพลิเคชัน
final atmosphereThemeProvider =
    StateNotifierProvider<AtmosphereThemeNotifier, AppAtmosphereTheme>((ref) {
  return AtmosphereThemeNotifier();
});
