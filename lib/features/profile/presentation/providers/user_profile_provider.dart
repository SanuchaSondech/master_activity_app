import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/datasources/user_profile_local_data_source.dart';
import '../../data/datasources/user_profile_remote_data_source.dart';
import '../../data/repositories/user_profile_repository_impl.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';

/// Provider สำหรับ Local Data Source ของโปรไฟล์
final userProfileLocalDataSourceProvider =
    Provider<UserProfileLocalDataSource>((ref) {
  return UserProfileLocalDataSource();
});

/// Provider สำหรับ Remote Data Source ของโปรไฟล์
final userProfileRemoteDataSourceProvider =
    Provider<UserProfileRemoteDataSource>((ref) {
  return UserProfileRemoteDataSource();
});

/// Provider หลักสำหรับ UserProfileRepository
final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  final local = ref.watch(userProfileLocalDataSourceProvider);
  final remote = ref.watch(userProfileRemoteDataSourceProvider);
  final repo = UserProfileRepositoryImpl(
    localDataSource: local,
    remoteDataSource: remote,
  );
  ref.onDispose(() => repo.dispose());
  return repo;
});

/// Notifier ควบคุมสถานะโปรไฟล์ของผู้ใช้ปัจจุบัน (Offline-First State)
class UserProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  FutureOr<UserProfile?> build() async {
    final user = ref.watch(currentUserProvider);
    final userId = user?.id ?? 'guest_user';

    final repo = ref.watch(userProfileRepositoryProvider);
    final profile = await repo.getProfile(userId);
    if (profile != null) return profile;

    // ถ้าไม่มี ให้สร้างโปรไฟล์เริ่มต้น
    final initialProfile = UserProfile.initial(
      userId,
      displayName: user?.userMetadata?['name'] as String? ?? 'นักผจญภัยมือใหม่',
      avatarUrl: user?.userMetadata?['avatar_url'] as String?,
    );
    await repo.saveProfile(initialProfile);
    return initialProfile;
  }

  /// อัปเดตข้อมูลโปรไฟล์ (Optimistic UI)
  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    DateTime? birthday,
    String? equippedTitle,
  }) async {
    final current = state.value;
    if (current == null) return;

    final updated = current.copyWith(
      displayName: displayName,
      avatarUrl: avatarUrl,
      birthday: birthday,
      equippedTitle: equippedTitle,
      updatedAt: DateTime.now(),
    );

    // ปรับ state บน UI ทันที 0ms
    state = AsyncData(updated);

    final repo = ref.read(userProfileRepositoryProvider);
    await repo.saveProfile(updated);
  }

  /// รีเฟรชโปรไฟล์จาก Local & Remote
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(currentUserProvider);
      final userId = user?.id ?? 'guest_user';
      final repo = ref.read(userProfileRepositoryProvider);
      return await repo.getProfile(userId);
    });
  }
}

/// Provider สำหรับ State ของโปรไฟล์ผู้ใช้
final userProfileProvider =
    AsyncNotifierProvider<UserProfileNotifier, UserProfile?>(() {
  return UserProfileNotifier();
});
