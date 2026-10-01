import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../models/user_profile_dto.dart';

/// 💾 Local Data Source จัดการตาราง `profiles` ใน SQLite และ Outbox Queue
class UserProfileLocalDataSource {
  final AppDatabase _dbHelper;

  UserProfileLocalDataSource({AppDatabase? dbHelper})
      : _dbHelper = dbHelper ?? AppDatabase.instance;

  /// ดึงข้อมูลโปรไฟล์จาก SQLite
  Future<UserProfileDto?> getProfile(String userId) async {
    try {
      final db = await _dbHelper.database;
      final results = await db.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (results.isNotEmpty) {
        return UserProfileDto.fromMap(results.first);
      }
      return null;
    } catch (e) {
      debugPrint('⚠️ UserProfileLocalDataSource.getProfile error: $e');
      return null;
    }
  }

  /// บันทึกหรืออัปเดตโปรไฟล์ลงใน SQLite พร้อมลงคิว Outbox สำหรับ Cloud Sync
  Future<void> saveProfile(UserProfileDto profile) async {
    try {
      final db = await _dbHelper.database;
      await db.transaction((txn) async {
        await txn.insert(
          'profiles',
          profile.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // บันทึกลง Outbox เพื่อรอส่งขึ้น Supabase
        await txn.insert(
          'local_pending_changes',
          {
            'id': DateTime.now().microsecondsSinceEpoch.toString(),
            'table_name': 'profiles',
            'record_id': profile.id,
            'action': 'UPDATE',
            'payload_json': jsonEncode(profile.toMap()),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      });
    } catch (e) {
      debugPrint('⚠️ UserProfileLocalDataSource.saveProfile error: $e');
      rethrow;
    }
  }

  /// อัปเดตข้อมูลเหรียญรางวัลและเลเวล EXP ลง SQLite ทันที
  Future<UserProfileDto?> updateAchievements({
    required String userId,
    required List<String> newlyUnlockedIds,
    required int addedExp,
  }) async {
    try {
      final db = await _dbHelper.database;
      UserProfileDto? updatedDto;

      await db.transaction((txn) async {
        final existing = await txn.query(
          'profiles',
          where: 'id = ?',
          whereArgs: [userId],
          limit: 1,
        );

        if (existing.isEmpty) return;

        final currentDto = UserProfileDto.fromMap(existing.first);
        final Set<String> updatedUnlockedSet = Set.from(currentDto.unlockedAchievements)
          ..addAll(newlyUnlockedIds);

        final int newExp = currentDto.currentExp + addedExp;
        // สูตรเลเวล: 100 EXP ต่อ 1 เลเวล (Level 1 เริ่มต้นที่ 0, Level 2 ที่ 100, etc.)
        final int newLevel = (newExp ~/ 100) + 1;
        final nowStr = DateTime.now().toIso8601String();

        updatedDto = UserProfileDto(
          id: currentDto.id,
          displayName: currentDto.displayName,
          avatarUrl: currentDto.avatarUrl,
          timezone: currentDto.timezone,
          birthday: currentDto.birthday,
          equippedTitle: currentDto.equippedTitle,
          currentLevel: newLevel,
          currentExp: newExp,
          unlockedAchievements: updatedUnlockedSet.toList(),
          createdAt: currentDto.createdAt,
          updatedAt: nowStr,
        );

        await txn.update(
          'profiles',
          updatedDto!.toMap(),
          where: 'id = ?',
          whereArgs: [userId],
        );

        await txn.insert(
          'local_pending_changes',
          {
            'id': DateTime.now().microsecondsSinceEpoch.toString(),
            'table_name': 'profiles',
            'record_id': userId,
            'action': 'UPDATE',
            'payload_json': jsonEncode(updatedDto!.toMap()),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      });

      return updatedDto;
    } catch (e) {
      debugPrint('⚠️ UserProfileLocalDataSource.updateAchievements error: $e');
      return null;
    }
  }
}
