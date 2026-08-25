import 'package:flutter/material.dart';
import '../widgets/calendar_shelf.dart';
import '../widgets/master_calendar.dart';

/// 📱 หน้าจอหลักของปฏิทิน (Calendar View)
/// โค้ดสะอาด แบ่งเป็น 3 ส่วนหลัก: 1.หิ้งไม้  2.ปฏิทินหลัก MasterCalendar  3.รายละเอียดกิจกรรม
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // 📌 State วันที่เลือกในตารางปฏิทิน (เตรียมไว้ส่งต่อให้ส่วนรายละเอียดด้านล่าง)
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Master Calendar'), centerTitle: true),
      // 📜 เลื่อนหน้าจอแนวตั้งได้ ป้องกันจอล้น
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ===============================================================
            // 🪵 1. หิ้งวางปฏิทิน
            // ===============================================================
            const CalendarShelf(),

            const SizedBox(height: 15),

            // ===============================================================
            // 📅 2. ปฏิทินหลัก (MasterCalendar Matrix 7x6)
            // ===============================================================
            MasterCalendar(
              onDateSelected: (date) {
                setState(() {
                  selectedDate = date;
                });
              },
            ),

            const SizedBox(height: 15),

            // ===============================================================
            // 📝 3. ส่วนรายละเอียดกิจกรรม (State reference พร้อมเชื่อมต่อ)
            // ===============================================================
            _CalendarDetailsSection(selectedDate: selectedDate),
          ],
        ),
      ),
    );
  }
}

/// 📝 ส่วนรายละเอียดกิจกรรม (Event Details Section)
class _CalendarDetailsSection extends StatelessWidget {
  final DateTime selectedDate;

  const _CalendarDetailsSection({required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_note_rounded,
              size: 36,
              color: Color(0xFF81B29A),
            ),
            const SizedBox(height: 8),
            Text(
              'กิจกรรมวันที่ ${selectedDate.day}/${selectedDate.month}/${selectedDate.year + 543}',
              style: const TextStyle(
                fontFamily: 'Prompt',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3D405B),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'ยังไม่มีกิจกรรมในวันนี้',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 13,
                color: Color(0xFF8D99AE),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
