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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5DDD3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Text(
                '🎨 โหมดตกแต่งโน้ตประจำวัน',
                style: TextStyle(
                  fontFamily: 'Prompt',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D405B),
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: currentElementCount >= maxQuota
                      ? const Color(0xFFE57373).withValues(alpha: 0.15)
                      : const Color(0xFF81B29A).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: currentElementCount >= maxQuota
                        ? const Color(0xFFE57373)
                        : const Color(0xFF81B29A),
                    width: 1,
                  ),
                ),
                child: Text(
                  '$currentElementCount/$maxQuota',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 9,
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
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  color: const Color(0xFFE57373),
                  tooltip: 'ลบชิ้นส่วนที่เลือก',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEEEE),
                    padding: const EdgeInsets.all(2),
                    minimumSize: const Size(24, 24),
                  ),
                ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                onPressed: onExitFocus,
                icon: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                label: const Text(
                  'เสร็จสิ้น',
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF81B29A),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: const Size(0, 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
