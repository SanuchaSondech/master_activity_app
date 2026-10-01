import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_state_provider.dart';
import '../features/auth/presentation/views/login_view.dart';
import '../features/auth/presentation/views/reset_password_view.dart';
import '../features/calendar/presentation/views/calendar_view.dart';
import '../features/profile/presentation/views/profile_screen.dart';

/// 🏰 นิยาม Page Transition สำหรับ go_router เมื่อ Auth สำเร็จ (Storybook Gateway Transition)
/// ซูมผ่านประตู (Scale 0.95 -> 1.0) พร้อมปรับแสงสว่างนวลตาเข้าสู่ห้องปฏิทิน (320ms, easeOutCubic)
CustomTransitionPage<void> buildCastleGatewayTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: ColoredBox(
      color: const Color(0xFFFFFDF9), // พื้นหลังโทนอบอุ่น ป้องกันหน้าขาววาบ
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // 1. ซูมผ่านประตู (Scale 0.95 -> 1.0)
      final scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      // 2. ปรับแสงสว่างนวลตาต้อนรับเข้าห้อง
      final fadeAnimation = Tween<double>(begin: 0.15, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeIn),
      );

      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: child,
        ),
      );
    },
  );
}

/// 🗝️ Global Navigator Key สำหรับเรียกใช้งาน Context นอก Widget Tree (เช่น แสดง Modal Dialog ความสำเร็จ)
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// 🚦 Production Router Configuration (Auth-Gated Application)
/// ควบคุมการนำทางและรักษาความปลอดภัยด้วย GoRouter + Riverpod:
/// - หากอยู่ในโหมดกู้คืนรหัสผ่าน (`isPasswordRecovery`) ➔ บังคับแสดงหน้า `/reset-password`
/// - หากยังไม่ล็อกอิน (`!isAuthenticated`) ➔ ดีดไปหน้า `/login`
/// - หากล็อกอินสำเร็จ (`isAuthenticated`) ➔ ส่งตรงไปยัง `/calendar`
final routerProvider = Provider<GoRouter>((ref) {
  // 1. ฟังเฉพาะ Listenable สำหรับสั่ง Refresh ไม่ re-create GoRouter ทั้งตัว
  final authRefresh = ref.watch(authRefreshListenableProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ref.read(isAuthenticatedProvider) ? '/calendar' : '/login',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      // 2. อ่านค่าแบบ lazy ตอนเกิด Event Redirect (ไม่ผูก watch ใน routerProvider ป้องกัน Router Re-creation)
      final isAuthenticated = ref.read(isAuthenticatedProvider);
      final isPasswordRecovery = ref.read(isPasswordRecoveryFlowProvider);

      final isResettingPassword = state.matchedLocation == '/reset-password';
      final isLoggingIn = state.matchedLocation == '/login';
      final isLoginCallback = state.matchedLocation.startsWith('/login-callback');

      // 1. ถ้าอยู่ในโหมดกู้คืนรหัสผ่าน (Password Recovery Flow) ➔ บังคับไปหน้า /reset-password
      if (isPasswordRecovery) {
        return isResettingPassword ? null : '/reset-password';
      }

      // ถ้าไม่ได้อยู่ในโหมดกู้คืนรหัสผ่าน แต่อยู่ที่หน้า /reset-password ➔ กลับสู่หน้าตามสถานะล็อกอิน
      if (isResettingPassword) {
        return isAuthenticated ? '/calendar' : '/login';
      }

      // 2. อยู่ในหน้ารับ Deep Link Callback ของ Supabase OAuth
      if (isLoginCallback) {
        // หากล็อกอินสำเร็จแล้ว ส่งเข้าหน้า calendar ทันที
        if (isAuthenticated) return '/calendar';
        // หากกำลังแกะ token จาก URL ให้รออยู่ที่หน้า callback ชั่วคราว ไม่ดีดกลับ login
        return null;
      }

      // 3. ยังไม่ได้ล็อกอิน และไม่ได้อยู่ที่หน้า /login ➔ ดีดไปหน้า /login
      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }

      // 4. ล็อกอินแล้ว แต่ยังอยู่ที่หน้า /login ➔ ส่งเข้าสู่หน้าปฏิทิน /calendar
      if (isAuthenticated && isLoggingIn) {
        return '/calendar';
      }

      return null; // อยู่ในหน้าที่ถูกต้องแล้ว ไม่ต้อง redirect
    },
    routes: [
      // 🚪 หน้าเข้าสู่ระบบและสมัครสมาชิก
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginView(),
      ),

      // 🔗 หน้าพักรับ Callback Deep Link จาก Google OAuth / Email Confirmation
      GoRoute(
        path: '/login-callback',
        name: 'login-callback',
        builder: (context, state) => const Scaffold(
          backgroundColor: Color(0xFFFFFDF9),
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFFD96B43),
            ),
          ),
        ),
      ),

      // 🔑 หน้าตั้งรหัสผ่านใหม่ (Password Recovery)
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordView(),
      ),

      // 📅 หน้าปฏิทินและพื้นที่กิจกรรมหลัก (Workspace) พร้อม Storybook Gateway Transition (Zoom 0.95 -> 1.0 + Fade)
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        pageBuilder: (context, state) => buildCastleGatewayTransition(
          context: context,
          state: state,
          child: const CalendarScreen(),
        ),
      ),

      // 👤 หน้าโปรไฟล์ผู้ใช้ฉบับเต็ม (Profile Screen)
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // หน้าแรก '/' ส่งต่อไปยัง /calendar
      GoRoute(
        path: '/',
        name: 'home',
        redirect: (context, state) => '/calendar',
      ),
    ],
  );
});
