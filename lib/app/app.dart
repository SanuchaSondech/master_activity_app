import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

/// Root Widget ของแอปพลิเคชัน ทำหน้าที่เชื่อมต่อ Router และ Theme
class MasterActivityApp extends ConsumerWidget {
  const MasterActivityApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ดึงการตั้งค่า GoRouter จาก Riverpod
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Master Activity App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // ธีมสว่าง
      darkTheme: AppTheme.darkTheme, // ธีมมืด
      themeMode: ThemeMode.system, // ปรับตามโหมดของระบบอุปกรณ์
      routerConfig: router,
    );
  }
}
