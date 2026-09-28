import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/calendar_shelf_item_model.dart';
import '../../../../core/models/focus_canvas_element_model.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/local/calendar_local_datasource.dart';
import '../datasources/remote/calendar_remote_datasource.dart';
import '../services/sync_service.dart';
import 'event_repository_impl.dart';
import 'focus_repository_impl.dart';
import 'shelf_repository_impl.dart';

export 'event_repository_impl.dart';
export 'focus_repository_impl.dart';
export 'shelf_repository_impl.dart';
export '../services/sync_service.dart';

/// 🚀 Composite Facade Repository (Modular Clean Architecture)
/// ทำหน้าที่เป็น Facade เชื่อมต่อระหว่าง 3 Repositories ย่อยและ SyncService
class CalendarRepositoryImpl implements CalendarRepository {
  final EventRepositoryImpl _eventRepo;
  final ShelfRepositoryImpl _shelfRepo;
  final FocusRepositoryImpl _focusRepo;
  final SyncService _syncService;
  SyncService get syncService => _syncService;

  Future<void> flushPendingSyncQueue({String? userId}) =>
      _syncService.flushPendingSyncQueue(userId: userId);

  CalendarRepositoryImpl({
    CalendarLocalDataSource? localDataSource,
    CalendarRemoteDataSource? remoteDataSource,
    NetworkInfo? networkInfo,
    SyncService? syncService,
    EventRepositoryImpl? eventRepository,
    ShelfRepositoryImpl? shelfRepository,
    FocusRepositoryImpl? focusRepository,
  })  : _syncService = syncService ??
            SyncService(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
            ),
        _eventRepo = eventRepository ??
            EventRepositoryImpl(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
              syncService: syncService,
            ),
        _shelfRepo = shelfRepository ??
            ShelfRepositoryImpl(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
              syncService: syncService,
              onDatabaseWipe: () {
                eventRepository?.clearAllCache();
                // ignore: deprecated_member_use_from_same_package
                FocusCanvasRepository.clearAll();
              },
              onCalendarDeleted: (calendarId) {
                eventRepository?.removeEventsForCalendar(calendarId);
              },
            ),
        _focusRepo = focusRepository ??
            FocusRepositoryImpl(
              localDataSource: localDataSource,
              remoteDataSource: remoteDataSource,
              networkInfo: networkInfo,
              syncService: syncService,
            );

  // ===========================================================================
  // 📅 1. EventRepository Delegation
  // ===========================================================================

  @override
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) =>
      _eventRepo.getEventsForDate(date);

  @override
  List<CalendarEvent> getEventsForDateSync(DateTime date) =>
      _eventRepo.getEventsForDateSync(date);

  @override
  Future<void> addEvent(CalendarEvent event) => _eventRepo.addEvent(event);

  @override
  Future<void> updateEvent(CalendarEvent event) => _eventRepo.updateEvent(event);

  @override
  Future<void> deleteEvent(CalendarEvent event) => _eventRepo.deleteEvent(event);

  // ===========================================================================
  // 🪵 2. ShelfRepository Delegation
  // ===========================================================================

  @override
  Future<List<CalendarShelfItem>> getShelfCalendars() =>
      _shelfRepo.getShelfCalendars();

  @override
  Future<void> addShelfCalendar(CalendarShelfItem item) =>
      _shelfRepo.addShelfCalendar(item);

  @override
  Future<void> updateShelfCalendar(String calendarId, CalendarShelfItem item) =>
      _shelfRepo.updateShelfCalendar(calendarId, item);

  @override
  Future<void> deleteShelfCalendar(String calendarId) =>
      _shelfRepo.deleteShelfCalendar(calendarId);

  @override
  Future<void> reorderShelfCalendars(List<String> orderedCalendarIds) =>
      _shelfRepo.reorderShelfCalendars(orderedCalendarIds);

  // Legacy fallback methods for index-based callers
  @override
  Future<void> updateShelfCalendarByIndex(int index, CalendarShelfItem item, {String? calendarId}) async {
    final list = await getShelfCalendars();
    final targetId = calendarId ?? (index >= 0 && index < list.length ? list[index].id : item.id);
    if (targetId != null) {
      await updateShelfCalendar(targetId, item);
    }
  }

  @override
  Future<void> deleteShelfCalendarByIndex(int index, {String? calendarId}) async {
    final list = await getShelfCalendars();
    final targetId = calendarId ?? (index >= 0 && index < list.length ? list[index].id : null);
    if (targetId != null) {
      await deleteShelfCalendar(targetId);
    }
  }

  @override
  Future<void> reorderShelfCalendarsByIndex(int oldIndex, int newIndex) async {
    final list = List<CalendarShelfItem>.from(await getShelfCalendars());
    if (oldIndex < 0 || oldIndex >= list.length) return;
    if (newIndex < 0 || newIndex >= list.length) return;
    if (oldIndex == newIndex) return;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    final ids = list.map((c) => c.id ?? '').where((id) => id.isNotEmpty).toList();
    await reorderShelfCalendars(ids);
  }

  // ===========================================================================
  // ✨ 3. FocusRepository Delegation
  // ===========================================================================

  @override
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date) =>
      _focusRepo.getFocusElements(date);

  @override
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements) =>
      _focusRepo.saveFocusElements(date, elements);

  @override
  Future<void> deleteFocusElement(String elementId) =>
      _focusRepo.deleteFocusElement(elementId);
}
