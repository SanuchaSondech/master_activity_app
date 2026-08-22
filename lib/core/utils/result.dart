import '../errors/failures.dart';

/// คลาส Result แบบ Type-Safe (Sealed Class) สำหรับส่งผลลัพธ์การทำงานข้าม Layer
/// โดยจะมี 2 สถานะเสมอ: [Success] (สำเร็จพร้อมข้อมูล) หรือ [FailureResult] (ล้มเหลวพร้อม Failure)
///
/// ตัวอย่างการใช้งานร่วมกับ Dart 3 Pattern Matching:
/// ```dart
/// switch (result) {
///   case Success(data: final data):
///     print('โหลดสำเร็จ: $data');
///   case FailureResult(failure: final failure):
///     print('เกิดข้อผิดพลาด: ${failure.message}');
/// }
/// ```
sealed class Result<T> {
  const Result();

  /// สร้างผลลัพธ์เมื่อทำงาน "สำเร็จ" พร้อมแนบข้อมูล [data]
  const factory Result.success(T data) = Success<T>;

  /// สร้างผลลัพธ์เมื่อทำงาน "ล้มเหลว" พร้อมแนบอ็อบเจกต์ [failure]
  const factory Result.failure(Failure failure) = FailureResult<T>;

  /// เช็คว่าผลลัพธ์สำเร็จหรือไม่ (คืนค่า true ถ้าสำเร็จ)
  bool get isSuccess => this is Success<T>;

  /// เช็คว่าผลลัพธ์ล้มเหลวหรือไม่ (คืนค่า true ถ้าล้มเหลว)
  bool get isFailure => this is FailureResult<T>;

  /// ดึงข้อมูลออกมาถ้าสำเร็จ หากล้มเหลวจะคืนค่าเป็น null
  T? get dataOrNull => switch (this) {
        Success(data: final d) => d,
        FailureResult() => null,
      };

  /// ดึง Failure ออกมาถ้าล้มเหลว หากสำเร็จจะคืนค่าเป็น null
  Failure? get failureOrNull => switch (this) {
        Success() => null,
        FailureResult(failure: final f) => f,
      };

  /// แปลงข้อมูลภายใน (Transform) ในกรณีที่ผลลัพธ์สำเร็จ
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success(data: final d) => Result.success(transform(d)),
      FailureResult(failure: final f) => Result.failure(f),
    };
  }

  /// ฟังก์ชันช่วยจัดการผลลัพธ์ทั้ง 2 กรณี (เมื่อสำเร็จทำอะไร / เมื่อล้มเหลวทำอะไร)
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    return switch (this) {
      Success(data: final d) => success(d),
      FailureResult(failure: final f) => failure(f),
    };
  }
}

/// อ็อบเจกต์สถานะ "สำเร็จ" บรรจุข้อมูล [data] ประเภท [T]
final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  String toString() => 'Success(data: $data)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> &&
          runtimeType == other.runtimeType &&
          data == other.data;

  @override
  int get hashCode => data.hashCode;
}

/// อ็อบเจกต์สถานะ "ล้มเหลว" บรรจุข้อผิดพลาด [failure]
final class FailureResult<T> extends Result<T> {
  final Failure failure;
  const FailureResult(this.failure);

  @override
  String toString() => 'FailureResult(failure: $failure)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FailureResult<T> &&
          runtimeType == other.runtimeType &&
          failure == other.failure;

  @override
  int get hashCode => failure.hashCode;
}
