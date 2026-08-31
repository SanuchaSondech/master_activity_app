import 'package:flutter/material.dart';
import '../widgets/calendar_details_section.dart';
import '../widgets/calendar_shelf.dart';
import '../widgets/master_calendar.dart';

/// 📱 หน้าจอหลักของปฏิทิน (Calendar View)
/// โค้ดสะอาด แบ่งเป็น 3 ส่วนหลัก:
///   1. หิ้งไม้ปฏิทิน (CalendarShelf)
///   2. ปฏิทินหลัก Matrix 7x6 (MasterCalendar)
///   3. รายละเอียดกิจกรรมประจำวัน & วันหยุด (CalendarDetailsSection)
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // 📌 State วันที่เลือกในตารางปฏิทิน (โดยค่าเริ่มต้นคือวันนี้ DateTime.now())
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Activity'),
        centerTitle: true,
      ),
      // 📜 เลื่อนหน้าจอแนวตั้งได้ ป้องกันจอล้นบนทุกขนาดหน้าจอ
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ===============================================================
            // 🪵 1. หิ้งวางปฏิทิน (CalendarShelf)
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
            // 📝 3. ส่วนแสดงรายละเอียดกิจกรรม & วันหยุดประจำวัน
            // ===============================================================
            CalendarDetailsSection(selectedDate: selectedDate),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
