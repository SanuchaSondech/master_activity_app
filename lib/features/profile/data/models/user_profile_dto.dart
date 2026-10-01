import 'dart:convert';
import '../../domain/entities/user_profile.dart';

/// 📦 Data Transfer Object (DTO) สำหรับเชื่อมต่อข้อมูลระหว่าง SQLite / Supabase และ UserProfile Entity
class UserProfileDto {
  final String id;
  final String? displayName;
  final String? avatarUrl;
  final String timezone;
  final String? birthday;
  final String equippedTitle;
  final int currentLevel;
  final int currentExp;
  final List<String> unlockedAchievements;
  final String createdAt;
  final String updatedAt;

  const UserProfileDto({
    required this.id,
    this.displayName,
    this.avatarUrl,
    required this.timezone,
    this.birthday,
    required this.equippedTitle,
    required this.currentLevel,
    required this.currentExp,
    required this.unlockedAchievements,
    required this.createdAt,
    required this.updatedAt,
  });

  /// แปลงจาก Map ของ SQLite / Supabase Row
  factory UserProfileDto.fromMap(Map<String, dynamic> map) {
    List<String> parsedAchievements = [];
    final rawAchievements = map['unlocked_achievements'];
    if (rawAchievements is String) {
      try {
        final decoded = jsonDecode(rawAchievements);
        if (decoded is List) {
          parsedAchievements = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        parsedAchievements = [];
      }
    } else if (rawAchievements is List) {
      parsedAchievements = rawAchievements.map((e) => e.toString()).toList();
    }

    return UserProfileDto(
      id: map['id'] as String,
      displayName: map['display_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      timezone: (map['timezone'] as String?) ?? 'Asia/Bangkok',
      birthday: map['birthday'] as String?,
      equippedTitle: (map['equipped_title'] as String?) ?? 'ผู้เริ่มต้น',
      currentLevel: (map['current_level'] as num?)?.toInt() ?? 1,
      currentExp: (map['current_exp'] as num?)?.toInt() ?? 0,
      unlockedAchievements: parsedAchievements,
      createdAt: (map['created_at'] as String?) ?? DateTime.now().toIso8601String(),
      updatedAt: (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }

  /// แปลงกลับเป็น Map สำหรับจัดเก็บลง SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'timezone': timezone,
      'birthday': birthday,
      'equipped_title': equippedTitle,
      'current_level': currentLevel,
      'current_exp': currentExp,
      'unlocked_achievements': jsonEncode(unlockedAchievements),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// แปลงกลับเป็น Map สำหรับจัดเก็บลง Supabase Cloud (public.profiles)
  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'id': id,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'timezone': timezone,
      'equipped_title': equippedTitle,
      'current_level': currentLevel,
      'current_exp': currentExp,
      'unlocked_achievements': unlockedAchievements,
      'updated_at': updatedAt,
    };
    if (birthday != null && birthday!.isNotEmpty) {
      map['birthday'] = birthday;
    }
    return map;
  }

  /// แปลงเป็น Clean Architecture Domain Entity
  UserProfile toDomain() {
    DateTime? parsedBirthday;
    if (birthday != null && birthday!.isNotEmpty) {
      try {
        parsedBirthday = DateTime.tryParse(birthday!);
      } catch (_) {
        parsedBirthday = null;
      }
    }

    DateTime parsedCreated;
    try {
      parsedCreated = DateTime.parse(createdAt);
    } catch (_) {
      parsedCreated = DateTime.now();
    }

    DateTime parsedUpdated;
    try {
      parsedUpdated = DateTime.parse(updatedAt);
    } catch (_) {
      parsedUpdated = DateTime.now();
    }

    return UserProfile(
      id: id,
      displayName: displayName ?? 'นักผจญภัยมือใหม่',
      avatarUrl: avatarUrl,
      timezone: timezone,
      birthday: parsedBirthday,
      equippedTitle: equippedTitle,
      currentLevel: currentLevel,
      currentExp: currentExp,
      unlockedAchievements: unlockedAchievements,
      createdAt: parsedCreated,
      updatedAt: parsedUpdated,
    );
  }

  /// แปลงจาก Domain Entity มาเป็น DTO
  factory UserProfileDto.fromDomain(UserProfile domain) {
    String? birthdayStr;
    if (domain.birthday != null) {
      final y = domain.birthday!.year.toString().padLeft(4, '0');
      final m = domain.birthday!.month.toString().padLeft(2, '0');
      final d = domain.birthday!.day.toString().padLeft(2, '0');
      birthdayStr = '$y-$m-$d';
    }

    return UserProfileDto(
      id: domain.id,
      displayName: domain.displayName,
      avatarUrl: domain.avatarUrl,
      timezone: domain.timezone,
      birthday: birthdayStr,
      equippedTitle: domain.equippedTitle,
      currentLevel: domain.currentLevel,
      currentExp: domain.currentExp,
      unlockedAchievements: domain.unlockedAchievements,
      createdAt: domain.createdAt.toIso8601String(),
      updatedAt: domain.updatedAt.toIso8601String(),
    );
  }
}
