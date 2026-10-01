import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:master_activity_app/features/calendar/data/datasources/local/local_completion_datasource.dart';
import 'package:master_activity_app/features/calendar/data/datasources/local/local_outbox_datasource.dart';
import 'package:sqflite/sqflite.dart';
import 'package:master_activity_app/core/database/app_database.dart';

/// Test double สำหรับ DatabaseExecutor / Transaction ในการทดสอบ LocalCompletionDataSource
class FakeDatabase implements Database {
  final Map<String, List<Map<String, dynamic>>> tables = {
    'event_completions': [],
    'local_pending_changes': [],
  };

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final list = tables[table] ?? [];
    if (where != null && whereArgs != null && whereArgs.isNotEmpty) {
      if (where.contains('event_id = ?')) {
        final evId = whereArgs[0];
        return list.where((row) => row['event_id'] == evId).toList();
      }
    }
    return list;
  }

  @override
  Future<List<Map<String, Object?>>> rawQuery(String sql, [List<Object?>? arguments]) async {
    final list = tables['event_completions'] ?? [];
    if (arguments != null && arguments.length >= 2) {
      final start = arguments[0].toString();
      final end = arguments[1].toString();
      return list.where((row) {
        final d = row['completed_date'].toString();
        return d.compareTo(start) >= 0 && d.compareTo(end) < 0;
      }).toList();
    }
    return list;
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    final list = tables.putIfAbsent(table, () => []);
    list.removeWhere((r) => r['id'] == values['id']);
    list.add(Map<String, dynamic>.from(values));
    return 1;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final list = tables[table] ?? [];
    if (where != null && where.contains('id = ?') && whereArgs != null) {
      final id = whereArgs[0];
      final before = list.length;
      list.removeWhere((r) => r['id'] == id);
      return before - list.length;
    }
    return 0;
  }

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action, {bool? exclusive}) async {
    final fakeTxn = FakeTransaction(this);
    return await action(fakeTxn);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTransaction implements Transaction {
  final FakeDatabase _db;
  FakeTransaction(this._db);

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) =>
      _db.insert(table, values, nullColumnHack: nullColumnHack, conflictAlgorithm: conflictAlgorithm);

  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) =>
      _db.delete(table, where: where, whereArgs: whereArgs);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAppDatabase implements AppDatabase {
  final FakeDatabase fakeDb = FakeDatabase();

  @override
  Future<Database> get database async => fakeDb;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LocalCompletionDataSource Tests', () {
    late FakeAppDatabase fakeDbHelper;
    late LocalOutboxDataSource outbox;
    late LocalCompletionDataSource completionDataSource;

    setUp(() {
      fakeDbHelper = FakeAppDatabase();
      outbox = LocalOutboxDataSource(dbHelper: fakeDbHelper);
      completionDataSource = LocalCompletionDataSource(
        dbHelper: fakeDbHelper,
        outbox: outbox,
      );
    });

    test('generateCompletionId produces deterministic UUIDv5', () {
      final id1 = LocalCompletionDataSource.generateCompletionId('event-1', '2026-10-02');
      final id2 = LocalCompletionDataSource.generateCompletionId('event-1', '2026-10-02');
      final id3 = LocalCompletionDataSource.generateCompletionId('event-1', '2026-10-03');

      expect(id1, id2);
      expect(id1, isNotEmpty);
      expect(id1, isNot(id3));
    });

    test('setCompleted with isCompleted=true inserts record and records outbox INSERT', () async {
      await completionDataSource.setCompleted(
        eventId: 'event-101',
        dateStr: '2026-10-02',
        isCompleted: true,
      );

      final completedDates = await completionDataSource.getCompletedDatesForEvent('event-101');
      expect(completedDates.contains('2026-10-02'), isTrue);

      final pending = await outbox.getPendingChanges();
      expect(pending.length, 1);
      expect(pending.first['table_name'], 'event_completions');
      expect(pending.first['action'], 'INSERT');

      final payload = jsonDecode(pending.first['payload_json'] as String);
      expect(payload['event_id'], 'event-101');
      expect(payload['completed_date'], '2026-10-02');
    });

    test('setCompleted with isCompleted=false deletes record and records outbox DELETE', () async {
      // First insert
      await completionDataSource.setCompleted(
        eventId: 'event-101',
        dateStr: '2026-10-02',
        isCompleted: true,
      );
      expect(fakeDbHelper.fakeDb.tables['event_completions']!.length, 1);

      // Now uncomplete
      await completionDataSource.setCompleted(
        eventId: 'event-101',
        dateStr: '2026-10-02',
        isCompleted: false,
      );

      final completedDates = await completionDataSource.getCompletedDatesForEvent('event-101');
      expect(completedDates.isEmpty, isTrue);

      final pending = await outbox.getPendingChanges();
      expect(pending.length, 2);
      expect(pending.last['table_name'], 'event_completions');
      expect(pending.last['action'], 'DELETE');
      expect(pending.last['payload_json'], isNull);
    });

    test('getCompletionsForMonth groups completed dates by event_id for target month', () async {
      await completionDataSource.setCompleted(
        eventId: 'event-A',
        dateStr: '2026-10-02',
        isCompleted: true,
      );
      await completionDataSource.setCompleted(
        eventId: 'event-A',
        dateStr: '2026-10-09',
        isCompleted: true,
      );
      await completionDataSource.setCompleted(
        eventId: 'event-B',
        dateStr: '2026-10-15',
        isCompleted: true,
      );
      await completionDataSource.setCompleted(
        eventId: 'event-C',
        dateStr: '2026-11-01', // Next month
        isCompleted: true,
      );

      final octCompletions = await completionDataSource.getCompletionsForMonth(DateTime(2026, 10, 1));
      expect(octCompletions.containsKey('event-A'), isTrue);
      expect(octCompletions['event-A']!.length, 2);
      expect(octCompletions['event-A']!.contains('2026-10-02'), isTrue);
      expect(octCompletions['event-A']!.contains('2026-10-09'), isTrue);

      expect(octCompletions.containsKey('event-B'), isTrue);
      expect(octCompletions['event-B']!.contains('2026-10-15'), isTrue);

      expect(octCompletions.containsKey('event-C'), isFalse);
    });

    test('syncFromServer upserts server records correctly into SQLite', () async {
      final serverRecords = [
        {
          'id': 'comp-uuid-1',
          'event_id': 'event-remote-1',
          'completed_date': '2026-10-05',
          'created_at': '2026-10-05T08:00:00Z',
        },
        {
          'event_id': 'event-remote-2',
          'completed_date': '2026-10-06',
        }
      ];

      await completionDataSource.syncFromServer(serverRecords);

      final event1Completions = await completionDataSource.getCompletedDatesForEvent('event-remote-1');
      expect(event1Completions.contains('2026-10-05'), isTrue);

      final event2Completions = await completionDataSource.getCompletedDatesForEvent('event-remote-2');
      expect(event2Completions.contains('2026-10-06'), isTrue);
    });
  });
}
