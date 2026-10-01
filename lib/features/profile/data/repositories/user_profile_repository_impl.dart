import 'dart:async';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_profile_local_data_source.dart';
import '../datasources/user_profile_remote_data_source.dart';
import '../models/user_profile_dto.dart';

/// 🏛️ การอิมพลีเมนต์ UserProfileRepository ตามสถาปัตยกรรม Offline-First 4 ระดับ (L1 RAM -> L2 Cache -> L3 Local SQLite -> L4 Cloud)
class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserProfileLocalDataSource _localDataSource;
  final UserProfileRemoteDataSource _remoteDataSource;

  // L1 In-Memory RAM Cache
  final Map<String, UserProfile> _memoryCache = {};

  // Broadcast Stream Controller สำหรับการแจ้งเตือน Realtime ภายในแอป
  final _profileStreamController = StreamController<UserProfile>.broadcast();

  UserProfileRepositoryImpl({
    UserProfileLocalDataSource? localDataSource,
    UserProfileRemoteDataSource? remoteDataSource,
  })  : _localDataSource = localDataSource ?? UserProfileLocalDataSource(),
        _remoteDataSource = remoteDataSource ?? UserProfileRemoteDataSource();

  @override
  Future<UserProfile?> getProfile(String userId) async {
    // 1. ตรวจสอบจาก L1 RAM Cache ก่อนเสมอเพื่อความเร็ว 0ms
    if (_memoryCache.containsKey(userId)) {
      return _memoryCache[userId];
    }

    // 2. ดึงจาก SQLite (L3 Local Storage)
    final localDto = await _localDataSource.getProfile(userId);
    if (localDto != null) {
      final domain = localDto.toDomain();
      _memoryCache[userId] = domain;
      _profileStreamController.add(domain);

      // แบ็กกราวด์: ตรวจเช็กเวอร์ชันล่าสุดจาก Supabase โดยไม่บล็อก UI
      unawaited(_syncRemoteProfileSilently(userId));
      return domain;
    }

    // 3. หากยังไม่มีใน Local เลย ให้ดึงจาก Cloud Remote
    final remoteDto = await _remoteDataSource.fetchRemoteProfile(userId);
    if (remoteDto != null) {
      await _localDataSource.saveProfile(remoteDto);
      final domain = remoteDto.toDomain();
      _memoryCache[userId] = domain;
      _profileStreamController.add(domain);
      return domain;
    }

    return null;
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    // 1. อัปเดต L1 RAM Cache ทันที (Optimistic UI)
    _memoryCache[profile.id] = profile;
    _profileStreamController.add(profile);

    final dto = UserProfileDto.fromDomain(profile);

    // 2. บันทึกลง SQLite และ Outbox Queue
    await _localDataSource.saveProfile(dto);

    // 3. พยายามส่งขึ้น Cloud ทันที (หากออฟไลน์จะซิงก์ภายหลังผ่าน Outbox)
    unawaited(_remoteDataSource.updateRemoteProfile(dto));
  }

  @override
  Future<UserProfile> unlockAchievements({
    required String userId,
    required List<String> newlyUnlockedIds,
    required int addedExp,
  }) async {
    final updatedDto = await _localDataSource.updateAchievements(
      userId: userId,
      newlyUnlockedIds: newlyUnlockedIds,
      addedExp: addedExp,
    );

    if (updatedDto != null) {
      final updatedDomain = updatedDto.toDomain();
      _memoryCache[userId] = updatedDomain;
      _profileStreamController.add(updatedDomain);
      unawaited(_remoteDataSource.updateRemoteProfile(updatedDto));
      return updatedDomain;
    }

    // Fallback กรณีที่ยังไม่มีโปรไฟล์ในเครื่อง ให้ดึงหรือสร้างก่อน
    final current = await getProfile(userId) ?? UserProfile.initial(userId);
    final Set<String> updatedSet = Set.from(current.unlockedAchievements)
      ..addAll(newlyUnlockedIds);
    final newExp = current.currentExp + addedExp;
    final newLevel = (newExp ~/ 100) + 1;

    final newProfile = current.copyWith(
      currentExp: newExp,
      currentLevel: newLevel,
      unlockedAchievements: updatedSet.toList(),
      updatedAt: DateTime.now(),
    );

    await saveProfile(newProfile);
    return newProfile;
  }

  @override
  Stream<UserProfile> watchProfile(String userId) {
    // เริ่มสตรีมข้อมูลที่มีอยู่ในหน่วยความจำทันทีก่อน
    return _profileStreamController.stream.where((p) => p.id == userId);
  }

  Future<void> _syncRemoteProfileSilently(String userId) async {
    try {
      final remoteDto = await _remoteDataSource.fetchRemoteProfile(userId);
      final localDto = await _localDataSource.getProfile(userId);

      if (remoteDto == null) {
        if (localDto != null) {
          unawaited(_remoteDataSource.updateRemoteProfile(localDto));
        }
        return;
      }

      if (localDto == null) {
        await _localDataSource.saveProfile(remoteDto);
        final domain = remoteDto.toDomain();
        _memoryCache[userId] = domain;
        _profileStreamController.add(domain);
        return;
      }

      // Smart Merge: รวบรวมเหรียญรางวัลจากทั้ง Local และ Supabase (Union Set)
      final localAchievements = Set<String>.from(localDto.unlockedAchievements);
      final remoteAchievements = Set<String>.from(remoteDto.unlockedAchievements);
      final mergedAchievements = {...localAchievements, ...remoteAchievements}.toList();

      final localHasNewProgress =
          localAchievements.difference(remoteAchievements).isNotEmpty ||
          localDto.currentExp > remoteDto.currentExp;

      final mergedExp = localDto.currentExp > remoteDto.currentExp
          ? localDto.currentExp
          : remoteDto.currentExp;
      final mergedLevel = localDto.currentLevel > remoteDto.currentLevel
          ? localDto.currentLevel
          : remoteDto.currentLevel;

      final remoteUpdatedAt = DateTime.tryParse(remoteDto.updatedAt) ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final localUpdatedAt = DateTime.tryParse(localDto.updatedAt) ??
          DateTime.fromMillisecondsSinceEpoch(0);

      final mergedDto = UserProfileDto(
        id: localDto.id,
        displayName: remoteUpdatedAt.isAfter(localUpdatedAt)
            ? (remoteDto.displayName ?? localDto.displayName)
            : (localDto.displayName ?? remoteDto.displayName),
        avatarUrl: remoteUpdatedAt.isAfter(localUpdatedAt)
            ? (remoteDto.avatarUrl ?? localDto.avatarUrl)
            : (localDto.avatarUrl ?? remoteDto.avatarUrl),
        timezone: localDto.timezone,
        birthday: remoteUpdatedAt.isAfter(localUpdatedAt)
            ? (remoteDto.birthday ?? localDto.birthday)
            : (localDto.birthday ?? remoteDto.birthday),
        equippedTitle: (remoteDto.equippedTitle.isNotEmpty &&
                remoteDto.equippedTitle != 'ผู้เริ่มต้น')
            ? remoteDto.equippedTitle
            : localDto.equippedTitle,
        currentLevel: mergedLevel,
        currentExp: mergedExp,
        unlockedAchievements: mergedAchievements,
        createdAt: localDto.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
      );

      // บันทึกสถานะรวมลง SQLite และ Memory Cache
      await _localDataSource.saveProfile(mergedDto);
      final domain = mergedDto.toDomain();
      _memoryCache[userId] = domain;
      _profileStreamController.add(domain);

      // หากฝั่ง Local มีความก้าวหน้าที่ Cloud ยังไม่มี ให้ส่งขึ้น Supabase ทันที
      if (localHasNewProgress) {
        unawaited(_remoteDataSource.updateRemoteProfile(mergedDto));
      }
    } catch (_) {}
  }

  @override
  void clearCache() {
    _memoryCache.clear();
  }

  void dispose() {
    _profileStreamController.close();
  }
}
