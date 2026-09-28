/// ผลลัพธ์ของการสมัครสมาชิก
class SignUpOutcome {
  final bool isSuccess;
  final bool requiresEmailConfirmation;
  final String? errorMessage;

  const SignUpOutcome({
    required this.isSuccess,
    required this.requiresEmailConfirmation,
    this.errorMessage,
  });
}

/// ผลลัพธ์ของการเข้าสู่ระบบ
class SignInOutcome {
  final bool isSuccess;
  final bool emailNotConfirmed;
  final String? errorMessage;

  const SignInOutcome({
    required this.isSuccess,
    this.emailNotConfirmed = false,
    this.errorMessage,
  });
}

/// 🏛️ Domain Layer: Auth Repository Interface
abstract class AuthRepository {
  /// เข้าสู่ระบบด้วยอีเมลและรหัสผ่าน
  Future<SignInOutcome> signInWithEmail({
    required String email,
    required String password,
  });

  /// สมัครสมาชิกใหม่
  Future<SignUpOutcome> signUpWithEmail({
    required String email,
    required String password,
  });

  /// เข้าสู่ระบบด้วย Google
  Future<bool> signInWithGoogle();

  /// ออกจากระบบ
  Future<void> signOut();

  /// ส่งลิงก์รีเซ็ตรหัสผ่าน
  Future<String?> resetPassword(String email);

  /// ส่งอีเมลยืนยันตัวตนใหม่อีกครั้ง
  Future<String?> resendConfirmation(String email);

  /// บันทึกรหัสผ่านใหม่ของผู้ใช้
  Future<String?> updatePassword(String newPassword);
}
