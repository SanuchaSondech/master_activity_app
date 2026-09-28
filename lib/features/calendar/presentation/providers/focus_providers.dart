import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../../domain/repositories/focus_repository.dart';
import 'sync_providers.dart';

/// ✨ Focus Repository Provider
final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return ref.watch(calendarRepositoryProvider);
});
