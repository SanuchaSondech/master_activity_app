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

    // 🎨 ติดตามธีมบรรยากาศปัจจุบันของทั้งแอปพลิเคชัน (Terracotta, Sage, Sky-Blue ฯลฯ)
    final activeAtmosphere = ref.watch(atmosphereThemeProvider);

    return MaterialApp.router(
      title: 'Master Activity App',
      debugShowCheckedModeBanner: false,
      theme: activeAtmosphere.toThemeData(isDark: false), // ธีมสว่างตามบรรยากาศที่เลือก
      darkTheme: activeAtmosphere.toThemeData(isDark: true), // ธีมมืดตามบรรยากาศที่เลือก
      themeMode: ThemeMode.system, // ปรับตามโหมดของระบบอุปกรณ์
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
