import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/theme_provider.dart';
import 'routes.dart';

/// Root Widget ของแอปพลิเคชัน ทำหน้าที่เชื่อมต่อ Router, Dynamic Global Theme, และระบบ Localization ภาษาไทย
class MasterActivityApp extends ConsumerWidget {
  const MasterActivityApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ดึงการตั้งค่า GoRouter จาก Riverpod
    final router = ref.watch(routerProvider);

    // 🎨 ติดตามชุด Theme Skin, Color Palette และ ThemeMode ปัจจุบัน (Decoupled Orthogonal Reactive Architecture)
    final activeSkin = ref.watch(activeThemeSkinProvider);
    final activePalette = ref.watch(activeColorPaletteProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'My Activity',
      debugShowCheckedModeBanner: false,
      theme: createThemedData(skin: activeSkin, palette: activePalette, isDark: false),
      darkTheme: createThemedData(skin: activeSkin, palette: activePalette, isDark: true),
      themeMode: themeMode, // โหมดแสงสว่างที่บันทึกค่าไว้ (Light / Dark / System)
      routerConfig: router,

      // 🇹🇭 ระบบรองรับภาษาไทยมาตรฐาน (Thai Localization & 24h Clock)
      locale: const Locale('th', 'TH'),
      supportedLocales: const [
        Locale('th', 'TH'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
