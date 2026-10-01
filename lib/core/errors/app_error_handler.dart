import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'failures.dart';

/// 🛡️ ศูนย์รวมการจัดการและแปลงข้อผิดพลาด (Exception / Error) ให้เป็น Failure และข้อความภาษาไทย
class AppErrorHandler {
  AppErrorHandler._();

  static const String msgUserEmailNotFound =
      'ไม่พบอีเมลของผู้ใช้ ไม่สามารถส่งลิงก์รีเซ็ตรหัสผ่านได้';
  static const String msgLoadProfileFailed =
      'ไม่สามารถโหลดข้อมูลโปรไฟล์ได้ กรุณาลองใหม่อีกครั้ง';
  static const String msgLoadProgressFailed =
      'ไม่สามารถดึงข้อมูลความคืบหน้าได้ กรุณาลองใหม่อีกครั้ง';

  /// แปลง Object หรือ Exception ใด ๆ ให้เป็น Failure object
  static Failure handle(Object error) {
    if (error is Failure) return error;

    if (error is PlatformException) {
      return handlePlatformException(error);
    }

    if (error is AuthException) {
      return handleAuthException(error);
    }

    if (error is PostgrestException) {
      return ServerFailure(
        'เกิดข้อผิดพลาดจากฐานข้อมูล: ${error.message}',
        code: error.code,
      );
    }

    return UnknownFailure('เกิดข้อผิดพลาด: $error');
  }

  /// แปลง PlatformException (Native Channel / Device / Image Picker)
  static PlatformFailure handlePlatformException(PlatformException e) {
    final code = e.code;
    final msg = e.message?.toLowerCase() ?? '';

    if (code == 'channel-error' || msg.contains('pigeon')) {
      return const PlatformFailure(
        'กรุณา Stop และกด Run แอปใหม่ (Full Rebuild) เพื่อติดตั้งโมดูลแกลเลอรีเข้าสู่ตัวแอป',
        code: 'channel-error',
      );
    }

    if (code == 'photo_access_denied' || msg.contains('permission')) {
      return const PlatformFailure(
        'แอปไม่ได้รับอนุญาตให้เข้าถึงรูปภาพ กรุณาเปิดสิทธิ์การเข้าถึงในการตั้งค่าอุปกรณ์',
        code: 'permission_denied',
      );
    }

    return PlatformFailure(
      'ไม่สามารถเลือกรูปภาพได้: ${e.message ?? e.code}',
      code: e.code,
    );
  }

  /// แปลง AuthException จาก Supabase ให้เป็นข้อความที่เข้าใจง่าย
  static AuthFailure handleAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('rate limit') ||
        msg.contains('over_email_send_rate_limit') ||
        msg.contains('too many requests')) {
      return const AuthFailure(
        'ระบบส่งอีเมลบ่อยเกินไป กรุณารอสักครู่ (ประมาณ 1 นาที) แล้วลองใหม่อีกครั้งนะเหมียว ⏳',
        code: 'rate_limit',
      );
    } else if (msg.contains('user already registered') ||
        msg.contains('already exists') ||
        msg.contains('user_already_exists')) {
      return const AuthFailure(
        'อีเมลนี้มีผู้ลงทะเบียนไว้แล้ว กรุณาสลับไปที่แท็บเข้าสู่ระบบ',
        code: 'user_already_exists',
      );
    } else if (msg.contains('email not confirmed') ||
        msg.contains('not confirmed')) {
      return const AuthFailure(
        'อีเมลนี้ยังไม่ได้ยืนยันตัวตน กรุณาตรวจสอบลิงก์ในกล่องข้อความของคุณ',
        code: 'email_not_confirmed',
      );
    } else if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_grant') ||
        msg.contains('wrong password')) {
      return const AuthFailure(
        'อีเมลหรือรหัสผ่านไม่ถูกต้อง กรุณาลองใหม่อีกครั้ง',
        code: 'invalid_credentials',
      );
    } else if (msg.contains('password should be at least') ||
        msg.contains('weak_password')) {
      return const AuthFailure(
        'รหัสผ่านต้องมีความยาวอย่างน้อย 6 ตัวอักษร',
        code: 'weak_password',
      );
    } else if (msg.contains('invalid email') ||
        msg.contains('email address is invalid')) {
      return const AuthFailure(
        'รูปแบบอีเมลไม่ถูกต้อง กรุณาตรวจสอบอีเมลอีกครั้ง',
        code: 'invalid_email',
      );
    } else if (msg.contains('network') ||
        msg.contains('socket') ||
        msg.contains('failed host lookup') ||
        msg.contains('connection refused')) {
      return const AuthFailure(
        'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาตรวจสอบการเชื่อมต่ออินเทอร์เน็ต',
        code: 'network_error',
      );
    }
    return AuthFailure(e.message, code: e.statusCode);
  }
}
