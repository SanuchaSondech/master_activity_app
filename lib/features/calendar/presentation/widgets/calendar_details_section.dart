import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/models/calendar_event_model.dart';
import '../../../../core/models/holiday_model.dart';
import '../../../../core/services/holiday_service.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/calendar_matrix_helper.dart';
import '../../data/datasources/calendar_mock_datasource.dart';

/// 📝 ส่วนที่ 3: แสดงรายละเอียดกิจกรรมประจำวัน (Daily Event Details Section)
/// โดยค่าเริ่มต้นจะแสดงรายการของวันนี้ (Today) ทั้งวันหยุดนักขัตฤกษ์ และรายการกิจกรรมที่จดไว้
class CalendarDetailsSection extends StatefulWidget {
  final DateTime selectedDate;
  final VoidCallback? onAddEvent;

  const CalendarDetailsSection({
    super.key,
    required this.selectedDate,
    this.onAddEvent,
  });

  @override
  State<CalendarDetailsSection> createState() => _CalendarDetailsSectionState();
}

class _CalendarDetailsSectionState extends State<CalendarDetailsSection> {
  List<CalendarEvent> _events = [];
  Holiday? _holiday;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDataForDate(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant CalendarDetailsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ถ้าวันที่เลือกเปลี่ยน ให้โหลดข้อมูลกิจกรรมและวันหยุดของวันใหม่ทันที
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month ||
        oldWidget.selectedDate.day != widget.selectedDate.day) {
      _loadDataForDate(widget.selectedDate);
    }
  }

  /// 🚀 โหลดกิจกรรมและวันหยุดของวันที่ระบุ
  Future<void> _loadDataForDate(DateTime date) async {
    setState(() => _isLoading = true);

    // 1. โหลดกิจกรรมจาก DataSource
    final events = await CalendarMockDataSource.instance.getEventsForDate(date);

    // 2. เช็ควันหยุดนักขัตฤกษ์
    Holiday? holiday;
    try {
      final holidayList = await HolidayService.instance.getHolidays(date.year);
      holiday = HolidayService.instance.getHolidayForDate(date, holidayList);
    } catch (_) {
      holiday = null;
    }

    if (mounted) {
      setState(() {
        _events = events;
        _holiday = holiday;
        _isLoading = false;
      });
    }
  }

  /// 🔘 สลับสถานะเสร็จสิ้นของกิจกรรม (Interactive Checklist)
  void _toggleEventCompletion(int index) {
    setState(() {
      final event = _events[index];
      _events[index] = event.copyWith(isCompleted: !event.isCompleted);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bool isToday = (widget.selectedDate.year == now.year &&
        widget.selectedDate.month == now.month &&
        widget.selectedDate.day == now.day);

    // ฟอร์แมตวันที่ภาษาไทย เช่น "วันจันทร์ที่ 31 สิงหาคม 2569"
    final String thaiDayName = CalendarMatrixHelper.thaiWeekdaysShort[widget.selectedDate.weekday % 7];
    final String thaiMonth = CalendarMatrixHelper.thaiMonths[widget.selectedDate.month - 1];
    final int thaiYear = widget.selectedDate.year + 543;
    final String formattedDate = 'วัน$thaiDayNameที่ ${widget.selectedDate.day} $thaiMonth $thaiYear';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7), // กระดาษโทนอุ่น
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================================================
          // 📌 1. หัวข้อวันที่ + ปุ่มกดเพิ่มกิจกรรม (+)
          // =================================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isToday ? 'วันนี้ 📌' : 'กิจกรรมประจำวัน 🗓️',
                        style: const TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3D405B),
                        ),
                      ),
                      if (isToday) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE07A5F).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Today',
                            style: TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE07A5F),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontFamily: 'Prompt',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8D99AE),
                    ),
                  ),
                ],
              ),

              // ➕ ปุ่มเพิ่มกิจกรรม
              ElevatedButton.icon(
                onPressed: widget.onAddEvent ?? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'เปิดฟอร์มเพิ่มกิจกรรมใหม่ (UI Demo)',
                        style: TextStyle(fontFamily: 'Prompt', fontSize: 13),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFFE07A5F),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE07A5F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'เพิ่มกิจกรรม',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0ECE3)),
          const SizedBox(height: 12),

          // =================================================================
          // 🛑 2. ป้ายวันหยุดนักขัตฤกษ์ (ถ้ามีในวันนั้น)
          // =================================================================
          if (_holiday != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1EF), // สีแดงชมพูอ่อน
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF8B4A8), width: 1.2),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: SvgPicture.asset(
                      AppAssets.holidayStopSvg,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _holiday!.localName,
                              style: const TextStyle(
                                fontFamily: 'Prompt',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD64545),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD64545),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'วันหยุดราชการ',
                                style: TextStyle(
                                  fontFamily: 'Prompt',
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_holiday!.name != _holiday!.localName)
                          Text(
                            _holiday!.name,
                            style: const TextStyle(
                              fontFamily: 'Prompt',
                              fontSize: 11,
                              color: Color(0xFFB06060),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // =================================================================
          // 📋 3. รายการกิจกรรมที่จดไว้ (Event Cards List)
          // =================================================================
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFFE07A5F),
                ),
              ),
            )
          else if (_events.isEmpty && _holiday == null)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _events.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final event = _events[index];
                return _buildEventCard(event, index);
              },
            ),
        ],
      ),
    );
  }

  /// 📭 Widget แสดงเมื่อไม่มีกิจกรรมในวันนั้น
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6EE),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5DDD3), width: 1),
              ),
              child: const Icon(
                Icons.wb_sunny_outlined,
                size: 28,
                color: Color(0xFFD4A373),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'ไม่มีกิจกรรมที่จดไว้ในวันนี้',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3D405B),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'แตะปุ่ม "เพิ่มกิจกรรม" ด้านบนเพื่อเริ่มบันทึก 📝',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 11,
                color: Color(0xFF8D99AE),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🗂️ การ์ดแสดงกิจกรรมแต่ละรายการ (Cozy Event Card)
  Widget _buildEventCard(CalendarEvent event, int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: event.isCompleted ? const Color(0xFFF9F7F4) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: event.isCompleted ? const Color(0xFFE5DDD3) : const Color(0xFFEDE8E1),
          width: 1.2,
        ),
        boxShadow: event.isCompleted
            ? null
            : [
                BoxShadow(
                  color: const Color(0x06000000),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔘 Interactive Checkbox (ปุ่มติ๊กถูก)
          GestureDetector(
            onTap: () => _toggleEventCompletion(index),
            child: Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2, right: 10),
              decoration: BoxDecoration(
                color: event.isCompleted ? event.color : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: event.isCompleted ? event.color : const Color(0xFFB0A8A0),
                  width: 1.5,
                ),
              ),
              child: event.isCompleted
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
          ),

          // 📝 รายละเอียดกิจกรรม
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // 🏷️ ป้ายหมวดหมู่ปฏิทิน (เช่น "งาน 💼")
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: event.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        event.calendarName,
                        style: TextStyle(
                          fontFamily: 'Prompt',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: event.color,
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // ⏰ เวลา
                    Text(
                      event.isAllDay
                          ? 'ตลอดวัน'
                          : '${event.startTime ?? ''} - ${event.endTime ?? ''}',
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8D99AE),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // 📌 ชื่อกิจกรรม
                Text(
                  event.title,
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: event.isCompleted ? const Color(0xFF9E9E9E) : const Color(0xFF3D405B),
                    decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),

                // 📍 รายละเอียดสถานที่ / โน้ต
                if (event.description != null && event.description!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFFA09B93)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          event.description!,
                          style: TextStyle(
                            fontFamily: 'Prompt',
                            fontSize: 11,
                            color: event.isCompleted ? const Color(0xFFBDBDBD) : const Color(0xFF8D99AE),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
