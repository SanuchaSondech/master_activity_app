import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/theme/theme.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../shared/coming_soon_dialog.dart';

/// 🏡 หีบสิทธิพิเศษพรีเมียมประตูโรงนา (Barn Door Accordion)
/// หัว Accordion โทนสีแอปริคอต-อำพันนุ่มนวล พร้อมการ์ดสิทธิประโยชน์ 4 รายการ
/// และปุ่มสมัครสมาชิกพร้อมสติกเกอร์ชานมไข่มุก
class BarnDoorAccordion extends StatefulWidget {
  const BarnDoorAccordion({super.key});

  @override
  State<BarnDoorAccordion> createState() => _BarnDoorAccordionState();
}

class _BarnDoorAccordionState extends State<BarnDoorAccordion>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;
  late final Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOutCubic,
    );
    _rotateAnimation = Tween<double>(begin: 0.0, end: math.pi).animate(
      CurvedAnimation(
        parent: _expandController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    HapticFeedback.lightImpact();
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }

  void _showSubscriptionNotice(BuildContext context, String planName) {
    HapticFeedback.selectionClick();
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => ComingSoonDialog(
        title: 'สมัครแผน $planName',
        message:
            'ระบบเชื่อมต่อการชำระเงินกำลังอยู่ในระหว่างการตั้งค่าความปลอดภัย รอเปิดตัวอย่างเป็นทางการในเร็วๆ นี้ครับ!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.woodDark, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.woodDark.withValues(alpha: 0.15),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // 🚪 แถบหัว Accordion (Barn Door Header Bar)
          GestureDetector(
            onTap: _toggleExpand,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF5CFB0), Color(0xFFE8B48F)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: _isExpanded
                    ? const BorderRadius.vertical(top: Radius.circular(18))
                    : BorderRadius.circular(18),
                border: Border.all(color: colors.woodDark, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A1C0B),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        IconAssets.crownConst,
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFFDE047),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ปลดล็อกฟีเจอร์ทั้งหมด',
                          style: GoogleFonts.prompt(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF3A1C0B),
                          ),
                        ),
                        Text(
                          'เริ่มต้นเพียง 49 บาท/เดือน',
                          style: GoogleFonts.prompt(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF5E361A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _rotateAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotateAnimation.value,
                        child: SvgPicture.asset(
                          IconAssets.chevronDownConst,
                          width: 16,
                          height: 16,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF3A1C0B),
                            BlendMode.srcIn,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 📜 เนื้อหาด้านในเมื่อกางออก (Collapsible Interior)
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // การ์ดสิทธิประโยชน์ 4 รายการ
                  const Row(
                    children: [
                      Expanded(
                        child: _PerkItemCard(
                          iconAsset: IconAssets.paletteConst,
                          title: 'ธีมและพาเลทสี',
                          benefit: 'ปลดล็อกทุกชนิด',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _PerkItemCard(
                          iconAsset: PerkAssets.homeDecorConst,
                          title: 'ของตกแต่งปฏิทิน',
                          benefit: '4 ➔ 12 ชิ้น',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        child: _PerkItemCard(
                          iconAsset: PerkAssets.calendarConst,
                          title: 'จำนวนปฏิทิน',
                          benefit: '3 ➔ 6 เล่ม',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _PerkItemCard(
                          iconAsset: PerkAssets.heartConst,
                          title: 'สนับสนุนนักพัฒนา',
                          benefit: 'ขอบคุณค้าบ 💖',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 🧋 ปุ่มแผนรายเดือน พร้อมสติกเกอร์ชานมไข่มุก
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 8),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE07A5F),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: colors.woodDark,
                                width: 1.8,
                              ),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () =>
                              _showSubscriptionNotice(context, 'รายเดือน (49 บาท)'),
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.prompt(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              children: const [
                                TextSpan(text: 'สมัครรายเดือน '),
                                TextSpan(
                                  text: '69',
                                  style: TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: Colors.white70,
                                  ),
                                ),
                                TextSpan(text: ' 49 บาท'),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // สติกเกอร์ชานมไข่มุก
                      Positioned(
                        top: -4,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE047),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: colors.woodDark,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colors.woodDark.withValues(alpha: 0.3),
                                offset: const Offset(0, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                IconAssets.bobaTeaConst,
                                width: 12,
                                height: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'เท่าชานม 1 แก้ว',
                                style: GoogleFonts.prompt(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF3A1C0B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // 📅 ปุ่มแผนรายปี
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: colors.wallPaper,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: colors.woodDark, width: 1.8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        _showSubscriptionNotice(context, 'รายปี (490 บาท)'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.prompt(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: colors.woodDark,
                            ),
                            children: const [
                              TextSpan(text: 'สมัครรายปี '),
                              TextSpan(
                                text: '690',
                                style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.black45,
                                ),
                              ),
                              TextSpan(text: ' 490 บาท/ปี'),
                            ],
                          ),
                        ),
                        Text(
                          '(เฉลี่ยเพียง 40.8 บาท/เดือน สุดคุ้ม!)',
                          style: GoogleFonts.prompt(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: colors.woodDark.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 📦 การ์ดสิทธิประโยชน์ย่อย
class _PerkItemCard extends StatelessWidget {
  final String iconAsset;
  final String title;
  final String benefit;

  const _PerkItemCard({
    required this.iconAsset,
    required this.title,
    required this.benefit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.wallPaper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.woodDark.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            iconAsset,
            width: 20,
            height: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.prompt(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.woodDark.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  benefit,
                  style: GoogleFonts.prompt(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.woodDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
