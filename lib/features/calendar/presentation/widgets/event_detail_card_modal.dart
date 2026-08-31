import 'package:flutter/material.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';

/// 🗂️ Modal แสดงการ์ดรายละเอียดกิจกรรมแบบเต็มจากกลางหน้าจอ (Center Modal)
/// รองรับการดูรายละเอียดและแก้ไขกิจกรรม
class EventDetailCardModal extends StatefulWidget {
  final CalendarEvent event;
  final ValueChanged<CalendarEvent>? onSave;

  const EventDetailCardModal({
    super.key,
    required this.event,
    this.onSave,
  });

  /// 🚀 ฟังก์ชันเปิด Modal ดูการ์ดกิจกรรมเด้งออกมาจากกึ่งกลางหน้าจอ
  static Future<void> show(
    BuildContext context, {
    required CalendarEvent event,
    ValueChanged<CalendarEvent>? onSave,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'EventDetail',
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, anim1, anim2) => Center(
        child: Material(
          color: Colors.transparent,
          child: EventDetailCardModal(
            event: event,
            onSave: onSave,
          ),
        ),
      ),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: curved,
          child: FadeTransition(
            opacity: anim,
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<EventDetailCardModal> createState() => _EventDetailCardModalState();
}

class _EventDetailCardModalState extends State<EventDetailCardModal> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event.title);
    _descController = TextEditingController(text: widget.event.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final updated = widget.event.copyWith(
      title: _titleController.text.trim().isNotEmpty ? _titleController.text.trim() : widget.event.title,
      description: _descController.text.trim(),
    );
    widget.onSave?.call(updated);
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final String thaiDayName = CalendarMatrixHelper.thaiWeekdaysShort[widget.event.date.weekday % 7];
    final String thaiMonth = CalendarMatrixHelper.thaiMonths[widget.event.date.month - 1];
    final int thaiYear = widget.event.date.year + 543;
    final String formattedDate = 'วัน$thaiDayNameที่ ${widget.event.date.day} $thaiMonth $thaiYear';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🪵 แถบหัวการ์ด พร้อมปุ่มปิด & ปุ่มแก้ไข
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.event.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.event.calendarName,
                    style: TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: widget.event.color,
                    ),
                  ),
                ),

                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        if (_isEditing) {
                          _saveChanges();
                        } else {
                          setState(() => _isEditing = true);
                        }
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: const Size(0, 30),
                      ),
                      icon: Icon(
                        _isEditing ? Icons.check_rounded : Icons.edit_rounded,
                        size: 16,
                        color: const Color(0xFFE07A5F),
                      ),
                      label: Text(
                        _isEditing ? 'บันทึก' : 'แก้ไข',
                        style: const TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE07A5F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF8D99AE)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 🏷️ ชื่อกิจกรรม
            if (_isEditing)
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D405B),
                ),
                decoration: const InputDecoration(
                  labelText: 'ชื่อกิจกรรม',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              )
            else
              Text(
                _titleController.text,
                style: const TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D405B),
                ),
              ),

            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF0ECE3)),
            const SizedBox(height: 12),

            // 📅 วันที่
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF8D99AE)),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3D405B),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ⏰ เวลา
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: Color(0xFF8D99AE)),
                const SizedBox(width: 8),
                Text(
                  widget.event.isAllDay
                      ? 'ตลอดทั้งวัน'
                      : '${widget.event.startTime ?? ''} - ${widget.event.endTime ?? ''}',
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 13,
                    color: Color(0xFF3D405B),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 📝 รายละเอียดเพิ่มเติม
            const Text(
              'บันทึกรายละเอียด:',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8D99AE),
              ),
            ),
            const SizedBox(height: 4),
            if (_isEditing)
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'พิมพ์รายละเอียดที่นี่...',
                  border: OutlineInputBorder(),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF6EE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEFE7DC), width: 1),
                ),
                child: Text(
                  _descController.text.isEmpty
                      ? 'ไม่มีรายละเอียดเพิ่มเติม'
                      : _descController.text,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 12.5,
                    color: Color(0xFF555B6E),
                    height: 1.4,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // 🔘 ปุ่มปิด
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_isEditing) _saveChanges();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE07A5F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'ตกลง',
                  style: TextStyle(fontFamily: 'Prompt', fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
