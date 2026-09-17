import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_state_provider.dart';
import '../features/auth/presentation/views/login_view.dart';
import '../features/calendar/presentation/views/calendar_view.dart';

/// 🚦 Production Router Configuration (Auth-Gated Application)
/// ควบคุมการนำทางและรักษาความปลอดภัยด้วย GoRouter + Riverpod:
/// - หากยังไม่ล็อกอิน (`!isAuthenticated`) จะถูกบังคับส่งไปหน้า `/login` เสมอ
/// - หากล็อกอินสำเร็จ (`isAuthenticated`) จะส่งตรงไปยัง `/calendar` อัตโนมัติ
final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = ref.watch(authRefreshListenableProvider);
  final isAuthenticated = ref.watch(isAuthenticatedProvider);

  return GoRouter(
    initialLocation: '/calendar',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';

      // 1. ยังไม่ได้ล็อกอิน และไม่ได้อยู่ที่หน้า /login ➔ ดีดไปหน้า /login
      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }

      // 2. ล็อกอินแล้ว แต่ยังอยู่ที่หน้า /login ➔ ส่งเข้าสู่หน้าปฏิทิน /calendar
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
