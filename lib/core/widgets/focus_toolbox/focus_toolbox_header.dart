import 'package:flutter/material.dart';

/// 🧰 แถบหัวข้อถาดเครื่องมือโฟกัส (Header, Quota Badge, Delete Button, Exit Button)
class FocusToolboxHeader extends StatelessWidget {
  final int currentElementCount;
  final int maxQuota;
  final bool hasSelection;
  final VoidCallback onDeleteSelected;
  final VoidCallback onExitFocus;

  const FocusToolboxHeader({
    super.key,
    required this.currentElementCount,
    required this.maxQuota,
    required this.hasSelection,
    required this.onDeleteSelected,
    required this.onExitFocus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text(
              'ถาดเครื่องเขียนโฟกัส ✏️',
              style: TextStyle(
                fontFamily: 'Prompt',
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3D405B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: currentElementCount >= maxQuota
                    ? const Color(0xFFE57373).withValues(alpha: 0.15)
                    : const Color(0xFF81B29A).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: currentElementCount >= maxQuota
                      ? const Color(0xFFE57373)
                      : const Color(0xFF81B29A),
                  width: 1,
                ),
              ),
              child: Text(
                '$currentElementCount/$maxQuota ชิ้น',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: currentElementCount >= maxQuota
                      ? const Color(0xFFD64545)
                      : const Color(0xFF4C8C6F),
                ),
              ),
            ),
          ],
        ),

        Row(
          children: [
            if (hasSelection)
              IconButton(
                onPressed: onDeleteSelected,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: const Color(0xFFE57373),
                tooltip: 'ลบชิ้นส่วนที่เลือก',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFFEEEE),
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(32, 32),
                ),
              ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: onExitFocus,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D405B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'เสร็จสิ้น',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
