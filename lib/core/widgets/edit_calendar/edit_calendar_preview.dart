import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/calendar_style.dart';
import '../mini_calendar_on_shelf/mini_calendar_on_shelf.dart';

/// 🖼️ Live Interactive Preview สำหรับดูผลลัพธ์ปฏิทินจิ๋วบนหิ้งไม้ พร้อมปุ่มสลับลำดับ < >
class EditCalendarPreview extends StatelessWidget {
  final CalendarStyle style;
  final Color headerColor;
  final String title;
  final bool showOrderControls;
  final bool canMoveLeft;
  final bool canMoveRight;
  final VoidCallback? onMoveLeft;
  final VoidCallback? onMoveRight;
  final int? currentIndex;
  final int? totalCount;

  const EditCalendarPreview({
    super.key,
    required this.style,
    required this.headerColor,
    required this.title,
    this.showOrderControls = false,
    this.canMoveLeft = false,
    this.canMoveRight = false,
    this.onMoveLeft,
    this.onMoveRight,
    this.currentIndex,
    this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ◀️ ปุ่มสลับลำดับไปทางซ้าย (ก่อนหน้า)
          if (showOrderControls) ...[
            _OrderArrowButton(
              icon: Icons.chevron_left_rounded,
              isEnabled: canMoveLeft,
              tooltip: 'ย้ายไปก่อนหน้า (ซ้าย)',
              onTap: onMoveLeft,
            ),
            const SizedBox(width: 14),
          ],

          // 🖼️ กล่อง Preview ปฏิทินจิ๋ว
          Container(
            width: 140,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 85,
                  child: MiniCalendarItem(
                    style: style,
                    headerColor: headerColor,
                    isSelected: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title.isEmpty ? 'ชื่อปฏิทิน' : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 12,
                    fontWeight: title.isEmpty ? FontWeight.normal : FontWeight.bold,
                    fontStyle: title.isEmpty ? FontStyle.italic : FontStyle.normal,
                    color: title.isEmpty ? const Color(0xFFC7BEB5) : const Color(0xFF3D405B),
                  ),
                ),
                if (showOrderControls && currentIndex != null && totalCount != null && totalCount! > 1) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFE9DE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'ลำดับที่ ${currentIndex! + 1} จาก $totalCount',
                      style: const TextStyle(
                        fontFamily: 'Prompt',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7D8597),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ▶️ ปุ่มสลับลำดับไปทางขวา (ถัดไป)
          if (showOrderControls) ...[
            const SizedBox(width: 14),
            _OrderArrowButton(
              icon: Icons.chevron_right_rounded,
              isEnabled: canMoveRight,
              tooltip: 'ย้ายไปถัดไป (ขวา)',
              onTap: onMoveRight,
            ),
          ],
        ],
      ),
    );
  }
}

/// 🔘 ปุ่มลูกศร < > สำหรับปรับลำดับบนหิ้ง
class _OrderArrowButton extends StatelessWidget {
  final IconData icon;
  final bool isEnabled;
  final String tooltip;
  final VoidCallback? onTap;

  const _OrderArrowButton({
    required this.icon,
    required this.isEnabled,
    required this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled
              ? () {
                  HapticFeedback.lightImpact();
                  onTap?.call();
                }
              : null,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: isEnabled ? 1.0 : 0.3,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6EE),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isEnabled ? const Color(0xFFD4C9BC) : const Color(0xFFE5DDD3),
                  width: 1.5,
                ),
                boxShadow: isEnabled
                    ? const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 24,
                  color: isEnabled ? const Color(0xFF3D405B) : const Color(0xFFC7BEB5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
