import 'package:flutter/material.dart';
import '../widgets/calendar_shelf.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Calendar'),
        centerTitle: true,
      ),
      // 📜 SingleChildScrollView ช่วยให้เลื่อนหน้าจอแนวตั้งได้ ป้องกันเนื้อหาล้นจอ (Overflow)
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🪵 1. หิ้งวางปฏิทิน
            const CalendarShelf(),

            const SizedBox(height: 15),

            // 📅 2. ปฏิทินหลัก
            Container(
              height: 380,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'ปฎิทินหลัก',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[900],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // 📝 3. ส่วนรายละเอียดกิจกรรม
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'ส่วนรายละเอียดกิจกรรม',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[900],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
