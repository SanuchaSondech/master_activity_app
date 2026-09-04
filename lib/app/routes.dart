import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/views/login_view.dart';
import '../features/calendar/presentation/views/calendar_view.dart';

// =========================================================================
// 📄 1. หน้าแรก (Home Screen) - เปรียบเหมือนหน้า index.js / page.jsx ใน Web
// =========================================================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold = โครงสร้างพื้นฐานของหน้าจอ (มี Header, Body, Background)
    return Scaffold(
      appBar: AppBar(
        title: const Text('หน้าแรก (Home Screen)'),
        centerTitle: true,
      ),
      // Center = คล้าย display: flex; justify-content: center; align-items: center;
      body: Center(
        // Column = คล้าย display: flex; flex-direction: column;
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'ยินดีต้อนรับสู่ Flutter!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 16,
            ), // เว้นระยะห่างแนวตั้ง (คล้าย margin-bottom: 16px)
            const Text(
              'สำหรับคนมาจากสาย JavaScript/React',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            // ปุ่มกดเพื่อเปลี่ยนหน้า (คล้าย <button onClick={() => router.push('/details')}>)
            ElevatedButton.icon(
              onPressed: () {
                // คำสั่งเปลี่ยนหน้าด้วย GoRouter
                context.push('/details');
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('ไปหน้าถัดไป (Details Screen)'),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 📄 2. หน้าที่สอง (Details Screen)
// =========================================================================
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('หน้ารายละเอียด (Details)')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'นี่คือหน้า Details!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            // ปุ่มกดย้อนกลับ (คล้าย <button onClick={() => router.back()}>)
            OutlinedButton.icon(
              onPressed: () {
                context.pop(); // ย้อนกลับหน้าก่อนหน้า
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('ย้อนกลับหน้าแรก (Back)'),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 🚦 3. ระบบ Routing (คล้าย React Router / Next.js Routing)
// =========================================================================
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/calendar', // หน้าเริ่มต้น (default route)
    routes: [
      // Route 0: หน้า Login / Sign-Up
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginView(),
      ),
      // Route 1: หน้าแรก '/'
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      // Route 2: หน้ารายละเอียด '/details'
      GoRoute(
        path: '/details',
        name: 'details',
        builder: (context, state) => const DetailScreen(),
      ),
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => const CalendarScreen(),
      ),
    ],
  );
});
