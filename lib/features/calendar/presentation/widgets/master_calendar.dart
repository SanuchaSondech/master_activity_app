import 'package:flutter/material.dart';
import '../../../../core/widgets/master_calendar/master_calendar.dart';

/// 📅 Feature Widget สำหรับปฏิทินหลัก (MasterCalendar)
class MasterCalendar extends StatelessWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;

  const MasterCalendar({
    super.key,
    this.initialDate,
    this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return CoreMasterCalendar(
      initialDate: initialDate,
      onDateSelected: onDateSelected,
    );
  }
}
