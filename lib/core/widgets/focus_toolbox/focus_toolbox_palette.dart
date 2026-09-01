import 'package:flutter/material.dart';

/// 🎨 ถาดเลือกเครื่องเขียนตามหมวดหมู่ (Post-it colors, Pins, Stickers)
/// กำหนดความสูงคงที่ (72px) สัดส่วนสมดุล ไม่ยืดตัวผิดรูป
class FocusToolboxPalette extends StatelessWidget {
  final int selectedCategoryIndex;
  final ValueChanged<Color> onAddPostit;
  final void Function(Color color, String emoji) onAddPin;
  final ValueChanged<String> onAddSticker;

  static const List<Map<String, dynamic>> postitColors = [
    {'name': 'เหลือง', 'color': Color(0xFFFEF9C3), 'border': Color(0xFFFDE047)},
    {'name': 'เขียวมินต์', 'color': Color(0xFFDCFCE7), 'border': Color(0xFF86EFAC)},
    {'name': 'ชมพูพีช', 'color': Color(0xFFFFE4E6), 'border': Color(0xFFFDA4AF)},
    {'name': 'ฟ้าละมุน', 'color': Color(0xFFE0F2FE), 'border': Color(0xFF7DD3FC)},
    {'name': 'ม่วงลาเวนเดอร์', 'color': Color(0xFFF3E8FF), 'border': Color(0xFFD8B4FE)},
    {'name': 'ส้มอ่อน', 'color': Color(0xFFFFEDD5), 'border': Color(0xFFFDBA74)},
  ];

  static const List<Map<String, dynamic>> pins = [
    {'name': 'หมุดแดง', 'color': Color(0xFFE07A5F), 'emoji': '📍'},
    {'name': 'หมุดทอง', 'color': Color(0xFFF4A261), 'emoji': '📌'},
    {'name': 'หมุดมินต์', 'color': Color(0xFF81B29A), 'emoji': '🟢'},
    {'name': 'หมุดฟ้า', 'color': Color(0xFF3D405B), 'emoji': '🔵'},
  ];

  static const List<String> stickers = [
    '🐱', '🌿', '☕', '☀️', '❤️', '🚩', '🏆', '✈️', '🎨', '💼', '⭐', '🌸'
  ];

  const FocusToolboxPalette({
    super.key,
    required this.selectedCategoryIndex,
    required this.onAddPostit,
    required this.onAddPin,
    required this.onAddSticker,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: 72,
        child: _buildCategoryList(),
      ),
    );
  }

  Widget _buildCategoryList() {
    if (selectedCategoryIndex == 0) {
      return _buildPostitPalette();
    } else if (selectedCategoryIndex == 1) {
      return _buildPinPalette();
    } else {
      return _buildStickerPalette();
    }
  }

  Widget _buildPostitPalette() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: postitColors.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final item = postitColors[index];
        final color = item['color'] as Color;
        final border = item['border'] as Color;

        return GestureDetector(
          onTap: () => onAddPostit(color),
          child: Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: border.withValues(alpha: 0.35),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.note_add_rounded, size: 22, color: Color(0xFF3D405B)),
                const SizedBox(height: 4),
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3D405B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPinPalette() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: pins.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final item = pins[index];
        final color = item['color'] as Color;
        final emoji = item['emoji'] as String;

        return GestureDetector(
          onTap: () => onAddPin(color, emoji),
          child: Container(
            width: 64,
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5DDD3), width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 4),
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3D405B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStickerPalette() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: stickers.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final emoji = stickers[index];

        return GestureDetector(
          onTap: () => onAddSticker(emoji),
          child: Container(
            width: 54,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5DDD3), width: 1.2),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
        );
      },
    );
  }
}
