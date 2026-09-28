import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_state_provider.dart';
import '../features/auth/presentation/views/login_view.dart';
import '../features/auth/presentation/views/reset_password_view.dart';
import '../features/calendar/presentation/views/calendar_view.dart';

/// 🚦 Production Router Configuration (Auth-Gated Application)
/// ควบคุมการนำทางและรักษาความปลอดภัยด้วย GoRouter + Riverpod:
/// - หากอยู่ในโหมดกู้คืนรหัสผ่าน (`isPasswordRecovery`) ➔ บังคับแสดงหน้า `/reset-password`
/// - หากยังไม่ล็อกอิน (`!isAuthenticated`) ➔ ดีดไปหน้า `/login`
/// - หากล็อกอินสำเร็จ (`isAuthenticated`) ➔ ส่งตรงไปยัง `/calendar`
final routerProvider = Provider<GoRouter>((ref) {
  // 1. ฟังเฉพาะ Listenable สำหรับสั่ง Refresh ไม่ re-create GoRouter ทั้งตัว
  final authRefresh = ref.watch(authRefreshListenableProvider);

  return GoRouter(
    initialLocation: '/calendar',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      // 2. อ่านค่าแบบ lazy ตอนเกิด Event Redirect (ไม่ผูก watch ใน routerProvider ป้องกัน Router Re-creation)
      final isAuthenticated = ref.read(isAuthenticatedProvider);
      final isPasswordRecovery = ref.read(isPasswordRecoveryFlowProvider);

      final isResettingPassword = state.matchedLocation == '/reset-password';
      final isLoggingIn = state.matchedLocation == '/login';

      // 1. ถ้าอยู่ในโหมดกู้คืนรหัสผ่าน (Password Recovery Flow) ➔ บังคับไปหน้า /reset-password
      if (isPasswordRecovery) {
        return isResettingPassword ? null : '/reset-password';
      }

      // ถ้าไม่ได้อยู่ในโหมดกู้คืนรหัสผ่าน แต่อยู่ที่หน้า /reset-password ➔ กลับสู่หน้าตามสถานะล็อกอิน
      if (isResettingPassword) {
        return isAuthenticated ? '/calendar' : '/login';
      }

      // 2. ยังไม่ได้ล็อกอิน และไม่ได้อยู่ที่หน้า /login ➔ ดีดไปหน้า /login
      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }

      // 3. ล็อกอินแล้ว แต่ยังอยู่ที่หน้า /login ➔ ส่งเข้าสู่หน้าปฏิทิน /calendar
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

      // 🔑 หน้าตั้งรหัสผ่านใหม่ (Password Recovery)
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordView(),
      ),

      // 📅 หน้าปฏิทินและพื้นที่กิจกรรมหลัก (Workspace)
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => const CalendarScreen(),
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
