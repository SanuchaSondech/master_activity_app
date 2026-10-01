import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import 'quest_track_evaluator.dart';

/// ⏱️ ตัวประเมินความสำเร็จหมวดหมู่สมาธิและการจดบันทึก (Focus & Diary Notes)
class FocusQuestEvaluator extends QuestTrackEvaluator {
  final AppDatabase _appDatabase;

  FocusQuestEvaluator({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  String get category => 'focus';

  @override
  Future<int> getCurrentValue(String userId) async {
    try {
      final Database db = await _appDatabase.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM focus_elements WHERE user_id = ?',
        [userId],
      );
      if (result.isNotEmpty && result.first['count'] != null) {
        return (result.first['count'] as num).toInt();
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }
}
