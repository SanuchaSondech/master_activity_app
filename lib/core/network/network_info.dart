import 'dart:io';

/// 🌐 สัญญา Interface สำหรับตรวจสอบการเชื่อมต่ออินเทอร์เน็ต (Dart 3 Pure Interface)
abstract interface class NetworkInfo {
  Future<bool> get isConnected;
}

/// ⚡ ตัวตรวจสอบการเชื่อมต่ออินเทอร์เน็ตจริง (Active DNS/Socket Ping)
class NetworkInfoImpl implements NetworkInfo {
  const NetworkInfoImpl();

  @override
  Future<bool> get isConnected async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(milliseconds: 1500));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
