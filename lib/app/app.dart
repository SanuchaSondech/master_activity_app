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

    // 🎨 ติดตามชุด Theme Bundle และ ThemeMode ปัจจุบันของแอปพลิเคชัน (Reactive Dynamic Theme & Light/Dark)
    final themeBundle = ref.watch(currentThemeBundleProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Master Activity App',
      debugShowCheckedModeBanner: false,
      theme: themeBundle.toThemeData(isDark: false), // ธีมสว่างตามที่เลือก
      darkTheme: themeBundle.toThemeData(isDark: true), // ธีมมืดตามที่เลือก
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
