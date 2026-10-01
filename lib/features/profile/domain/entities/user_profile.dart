import 'package:flutter/foundation.dart';

/// 👤 โมเดลโปรไฟล์ผู้ใช้ (Clean Architecture Domain Entity)
/// ตัวแทนข้อมูลโปรไฟล์ระดับแอปพลิเคชัน พร้อมสถานะความก้าวหน้าและการปลดล็อกเหรียญตรา
@immutable
class UserProfile {
  final String id;
  final String displayName;
  final String? avatarUrl;
  final String timezone;
  final DateTime? birthday;
  final String equippedTitle;
  final int currentLevel;
  final int currentExp;
  final List<String> unlockedAchievements;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    this.timezone = 'Asia/Bangkok',
    this.birthday,
    this.equippedTitle = 'ยอดนักจัดการเวลา',
    this.currentLevel = 1,
    this.currentExp = 0,
    this.unlockedAchievements = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// ค่าเริ่มต้นเมื่อผู้ใช้ยังไม่ได้กำหนดข้อมูล
  factory UserProfile.initial(String id, {String? displayName, String? avatarUrl}) {
    final now = DateTime.now();
    return UserProfile(
      id: id,
      displayName: displayName ?? 'นักผจญภัยมือใหม่',
      avatarUrl: avatarUrl,
      timezone: 'Asia/Bangkok',
      birthday: null,
      equippedTitle: 'ยอดนักจัดการเวลา',
      currentLevel: 1,
      currentExp: 0,
      unlockedAchievements: const [],
      createdAt: now,
      updatedAt: now,
    );
  }

  /// ตรวจสอบว่าปลดล็อกเหรียญหรือภารกิจ ID นี้ไปแล้วหรือยัง
  bool hasUnlocked(String achievementId) =>
      unlockedAchievements.contains(achievementId);

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? avatarUrl,
    String? timezone,
    DateTime? birthday,
    bool clearBirthday = false,
    String? equippedTitle,
    int? currentLevel,
    int? currentExp,
    List<String>? unlockedAchievements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      timezone: timezone ?? this.timezone,
      birthday: clearBirthday ? null : (birthday ?? this.birthday),
      equippedTitle: equippedTitle ?? this.equippedTitle,
      currentLevel: currentLevel ?? this.currentLevel,
      currentExp: currentExp ?? this.currentExp,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          displayName == other.displayName &&
          avatarUrl == other.avatarUrl &&
          timezone == other.timezone &&
          birthday == other.birthday &&
          equippedTitle == other.equippedTitle &&
          currentLevel == other.currentLevel &&
          currentExp == other.currentExp &&
          listEquals(unlockedAchievements, other.unlockedAchievements) &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      displayName.hashCode ^
      avatarUrl.hashCode ^
      timezone.hashCode ^
      birthday.hashCode ^
      equippedTitle.hashCode ^
      currentLevel.hashCode ^
      currentExp.hashCode ^
      Object.hashAll(unlockedAchievements) ^
      createdAt.hashCode ^
      updatedAt.hashCode;
}
