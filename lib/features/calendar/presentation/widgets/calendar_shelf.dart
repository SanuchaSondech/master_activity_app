import 'package:flutter/material.dart';
import '../../../../core/widgets/mini_calendar_on_shelf/mini_calendar_on_shelf.dart';
import '../../data/datasources/calendar_mock_datasource.dart';

/// 🪵 Widget หิ้งปฏิทินประจำฟีเจอร์ Calendar (ดึงข้อมูลจาก CalendarMockDataSource)
class CalendarShelf extends StatefulWidget {
  const CalendarShelf({super.key});

  @override
  State<CalendarShelf> createState() => _CalendarShelfState();
}

class _CalendarShelfState extends State<CalendarShelf> {
  // 📌 สถานะเก็บว่ากำลังเลือกปฏิทินอันไหนอยู่ (ใช้ Set เพื่อให้เลือกได้หลายอัน เช่น {0, 1})
  final Set<int> selectedIndices = {0};

  // รายการปฏิทินที่ดึงมาจาก DataSource
  List<CalendarShelfItem> _calendars = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCalendars();
  }

  /// 🚀 โหลดข้อมูลปฏิทินจำลองจาก Mock DataSource
  Future<void> _loadCalendars() async {
    final data = await CalendarMockDataSource.instance.getShelfCalendars();
    if (mounted) {
      setState(() {
        _calendars = data;
        _isLoading = false;
      });
    }
  }

  void _handleToggle(int index) {
    setState(() {
      if (selectedIndices.contains(index)) {
        // สามารถกดปิดได้ทั้งหมดอย่างอิสระ
        selectedIndices.remove(index);
      } else {
        // เพิ่มเข้าไปในชุดที่เลือก
        selectedIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(height: 125);
    }

    return CoreCalendarShelf(
      items: _calendars,
      selectedIndices: selectedIndices,
      onToggleIndex: _handleToggle,
    );
  }
}
