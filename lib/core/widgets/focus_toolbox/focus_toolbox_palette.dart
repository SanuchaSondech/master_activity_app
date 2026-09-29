import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';

/// 🎨 ถาดเลือกเครื่องเขียนตามหมวดหมู่ (Post-it colors, Pins, Stickers)
class FocusToolboxPalette extends StatelessWidget {
  final int selectedCategoryIndex;
  final ValueChanged<Color> onAddPostit;
  final void Function(Color color, String asset) onAddPin;
  final ValueChanged<String> onAddSticker;

  static const List<Map<String, dynamic>> postitColors = [
    {'name': 'เหลือง', 'color': Color(0xFFFEF9C3), 'border': Color(0xFFFDE047)},
    {'name': 'เขียวมินต์', 'color': Color(0xFFDCFCE7), 'border': Color(0xFF86EFAC)},
    {'name': 'ชมพูพีช', 'color': Color(0xFFFFE4E6), 'border': Color(0xFFFDA4AF)},
    {'name': 'ฟ้าละมุน', 'color': Color(0xFFE0F2FE), 'border': Color(0xFF7DD3FC)},
    {'name': 'ม่วงลาเวนเดอร์', 'color': Color(0xFFF3E8FF), 'border': Color(0xFFD8B4FE)},
    {'name': 'ส้มอ่อน', 'color': Color(0xFFFFEDD5), 'border': Color(0xFFFDBA74)},
  ];

  static final List<Map<String, dynamic>> pins = [
    {'name': 'หมุดคลาสสิก', 'color': const Color(0xFFE53E3E), 'asset': AppAssets.pin.classic},
    {'name': 'หมุดกลม', 'color': const Color(0xFFED8936), 'asset': AppAssets.pin.round},
    {'name': 'คลิปหนีบ', 'color': const Color(0xFFD97706), 'asset': AppAssets.pin.paperclip},
    {'name': 'หมุดดาว', 'color': const Color(0xFFF59E0B), 'asset': AppAssets.pin.star},
    {'name': 'หมุดหัวใจ', 'color': const Color(0xFFF43F5E), 'asset': AppAssets.pin.heart},
    {'name': 'ไม้หนีบ', 'color': const Color(0xFFD97706), 'asset': AppAssets.pin.wooden},
  ];

  static final List<Map<String, String>> stickers = [
    {'name': 'ดวงอาทิตย์', 'asset': AppAssets.sticker.sun},
    {'name': 'น้องหมี', 'asset': AppAssets.sticker.bear},
    {'name': 'กาแฟ', 'asset': AppAssets.sticker.coffee},
    {'name': 'ใบไม้', 'asset': AppAssets.sticker.plant},
    {'name': 'ประกายดาว', 'asset': AppAssets.sticker.sparkle},
    {'name': 'หัวใจ', 'asset': AppAssets.sticker.heart},
    {'name': 'เทปวาชิ', 'asset': AppAssets.sticker.washi},
    {'name': 'แมวน้อย', 'asset': AppAssets.sticker.cat},
    {'name': 'กล้อง', 'asset': AppAssets.sticker.camera},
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
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final item = postitColors[index];
        final color = item['color'] as Color;
        final border = item['border'] as Color;

        return GestureDetector(
          onTap: () => onAddPostit(color),
          child: Container(
            width: 66,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: border.withValues(alpha: 0.25),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.note_add_rounded, size: 18, color: Color(0xFF3D405B)),
                const SizedBox(height: 2),
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 9,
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
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final item = pins[index];
        final color = item['color'] as Color;
        final asset = item['asset'] as String;

        return GestureDetector(
          onTap: () => onAddPin(color, asset),
          child: Container(
            width: 58,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5DDD3), width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(asset, width: 22, height: 22),
                const SizedBox(height: 2),
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Prompt',
                    fontSize: 8.5,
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
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final item = stickers[index];
        final asset = item['asset']!;

        return _CornerPeelStickerSlot(
          asset: asset,
          onTap: () => onAddSticker(asset),
        );
      },
    );
  }
}

/// Sticker item that curls its corner when pressed (Corner Peel, 120ms)
class _CornerPeelStickerSlot extends StatefulWidget {
  final String asset;
  final VoidCallback onTap;

  const _CornerPeelStickerSlot({
    required this.asset,
    required this.onTap,
  });

  @override
  State<_CornerPeelStickerSlot> createState() => _CornerPeelStickerSlotState();
}

class _CornerPeelStickerSlotState extends State<_CornerPeelStickerSlot> {
  bool _isPeeling = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPeeling = true),
      onTapUp: (_) => setState(() => _isPeeling = false),
      onTapCancel: () => setState(() => _isPeeling = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPeeling ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedRotation(
          turns: _isPeeling ? (4.0 / 360) : 0.0,
          duration: const Duration(milliseconds: 120),
          alignment: Alignment.bottomRight,
          child: Container(
            width: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5DDD3), width: 1.2),
              boxShadow: _isPeeling
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(1, 3),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: SvgPicture.asset(widget.asset, width: 28, height: 28),
            ),
          ),
        ),
      ),
    );
  }
}
