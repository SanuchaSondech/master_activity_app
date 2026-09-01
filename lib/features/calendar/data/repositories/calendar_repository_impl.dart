import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/calendar_mock_datasource.dart';

/// 🔧 Implementation ปัจจุบัน = Mock
/// อนาคต: swap ตรงนี้เป็น Supabase — Widget ไม่ต้องรู้เลย
class CalendarRepositoryImpl implements CalendarRepository {
  final CalendarMockDataSource _ds;

  CalendarRepositoryImpl({CalendarMockDataSource? dataSource})
      : _ds = dataSource ?? CalendarMockDataSource.instance;

  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) =>
      _ds.getEventsForDate(date);

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) =>
      _ds.getEventsForDateSync(date);

  @override
  Future<void> addEvent(CalendarEvent event) async => _ds.addEvent(event);

  @override
  Future<void> deleteEvent(CalendarEvent event) async => _ds.deleteEvent(event);

  @override
  Future<void> updateEvent(CalendarEvent event) async {
    final events = _ds.getEventsForDateSync(event.date);
    final updated = events.map((e) => e.id == event.id ? event : e).toList();
    _ds.saveEventsForDate(event.date, updated);
  }

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() =>
      _ds.getShelfCalendars();

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) async =>
      _ds.addShelfCalendar(item);

  @override
  Future<void> updateShelfCalendar(int index, CalendarShelfItem item) async =>
      _ds.updateShelfCalendar(index, item);

  @override
  Future<void> deleteShelfCalendar(int index) async =>
      _ds.deleteShelfCalendar(index);
}
