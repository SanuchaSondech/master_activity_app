import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';

/// 🎡 วงล้อเลือกวันเกิดสไตล์ Rustic Storybook Wheel (CupertinoDatePicker Wrapper)
/// มอบประสบการณ์การหมุนที่ลื่นไหล พร้อม Haptic Feedback และปุ่มยืนยันสไตล์งานไม้
class BirthdayWheelDialog extends StatefulWidget {
  final DateTime? initialDate;

  const BirthdayWheelDialog({
    super.key,
    this.initialDate,
  });

  @override
  State<BirthdayWheelDialog> createState() => _BirthdayWheelDialogState();
}

class _BirthdayWheelDialogState extends State<BirthdayWheelDialog> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime(2000, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.88,
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.woodDark, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: colors.woodDark.withValues(alpha: 0.35),
                offset: const Offset(0, 8),
                blurRadius: 16,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎂 หัวเรื่อง Modal
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cake_rounded,
                    color: colors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'เลือกวันเกิดของคุณ',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.prompt(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: colors.woodDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'หมุนวงล้อเพื่อกำหนดวันเกิดและรับคำอวยพรพิเศษ',
                textAlign: TextAlign.center,
                style: GoogleFonts.prompt(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.woodDark.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),

              // 🎡 ตัวเลือกวงล้อสไตล์ Cupertino Wheel
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: colors.wallPaper,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.woodDark.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: GoogleFonts.prompt(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colors.woodDark,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: _selectedDate,
                      minimumYear: 1920,
                      maximumYear: DateTime.now().year,
                      maximumDate: DateTime.now(),
                      onDateTimeChanged: (DateTime newDate) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedDate = newDate;
                        });
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 🔘 ปุ่มยกเลิกและบันทึก
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: colors.woodDark, width: 1.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: colors.surface,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'ยกเลิก',
                        style: GoogleFonts.prompt(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.woodDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: colors.woodDark, width: 1.8),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        Navigator.of(context).pop(_selectedDate);
                      },
                      child: Text(
                        'บันทึกวันเกิด',
                        style: GoogleFonts.prompt(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
