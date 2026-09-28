import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/models/focus_canvas_element_model.dart';

/// ✨ Data Source จัดการตาราง `focus_elements` บน Supabase Cloud
class RemoteFocusDataSource {
  final SupabaseClient? supabase;

  RemoteFocusDataSource({this.supabase});

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// ดึงชิ้นส่วนกระดาน Focus Canvas ของวันนั้นจาก Supabase
  Future<List<FocusCanvasElement>> getElementsByDate(
    DateTime date, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return [];

    final dateStr = _formatDate(date);

    final response = await client
        .from('focus_elements')
        .select()
        .eq('user_id', userId)
        .eq('target_date', dateStr);

    return (response as List).map((json) => FocusCanvasElement.fromMap(json)).toList();
  }

  /// บันทึก/อัปเดตชิ้นส่วน 1 ชิ้นขึ้น Supabase
  Future<void> saveElement(
    FocusCanvasElement element, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    final map = element.toMap(userId: userId);
    await client.from('focus_elements').upsert(map);
  }

  /// ลบชิ้นส่วน 1 ชิ้นบน Supabase
  Future<void> deleteElement(
    String elementId, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) {
      throw StateError('Supabase client is uninitialized');
    }

    await client
        .from('focus_elements')
        .delete()
        .eq('id', elementId)
        .eq('user_id', userId);
  }

  /// บันทึก/อัปเดตองค์ประกอบทั้งหมดของวันนั้นขึ้น Supabase Cloud ทันที
  Future<void> saveAllElementsForDate(
    DateTime date,
    List<FocusCanvasElement> elements, {
    required String userId,
  }) async {
    final client = supabase;
    if (client == null) return;

    final dateStr = _formatDate(date);
    await client
        .from('focus_elements')
        .delete()
        .eq('user_id', userId)
        .eq('target_date', dateStr);

    if (elements.isNotEmpty) {
      final maps = elements.map((e) => e.toMap(userId: userId)).toList();
      await client.from('focus_elements').insert(maps);
    }
  }
}
