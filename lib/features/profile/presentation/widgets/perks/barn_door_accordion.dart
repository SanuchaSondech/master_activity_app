import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:master_activity_app/core/utils/app_assets.dart';
import '../shared/coming_soon_dialog.dart';

/// 🏡 หีบสิทธิพิเศษพรีเมียมประตูโรงนา (Barn Door Accordion)
/// ถอดรหัสเป๊ะ 1:1 จาก Prototype (.barn-membership-container):
/// - Section Headline ด้านนอก: ไอคอนมงกุฎ (20px) + "สิทธิพิเศษพรีเมียม" (16px w800 #2B1D16)
/// - ตัวกล่องหีบ: ขอบ 2px #452E1E รัศมี 14px พื้นหลัง #FFFDF9 เงา 0 2.5px 0 #452E1E
/// - แถบหัวคลิกเพื่อเปิด-ปิด: พื้นเกรเดียนท์อุ่นแอปริคอต (#F5CFB0 -> #E8B48F), ไอคอนมงกุฎ, แท็กปุ่มลูกศรหมุน
/// - การ์ดสิทธิพิเศษแนวตั้ง (Friendly Perks List): ธีมและพาเลทสี, ตกแต่งปฏิทิน, จำนวนปฏิทิน, สนับสนุนผู้พัฒนา
/// - ปุ่มสมัครรายเดือนสี Terracotta พร้อมสติกเกอร์ชานมไข่มุกเฉียง
/// - ปุ่มสมัครรายปีสีครีม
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. หัวเรื่องภายนอก Section Headline
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                IconAssets.crownConst,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF2B1D16),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'สิทธิพิเศษพรีเมียม',
                style: GoogleFonts.prompt(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B1D16),
                ),
              ),
            ],
          ),
        ),

        // 2. ตัวกล่อง Accordion สไตล์ประตูโรงนา
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF452E1E), width: 2.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF452E1E),
                offset: Offset(0, 2.5),
                blurRadius: 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                // 🚪 แถบหัวกดเปิด-ปิด Accordion (.barn-header-bar)
                GestureDetector(
                  onTap: _toggleExpand,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF5CFB0), Color(0xFFE8B48F)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                IconAssets.crownConst,
                                width: 18,
                                height: 18,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF3A1C0B),
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ปลดล็อกฟีเจอร์ทั้งหมด',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.prompt(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF3A1C0B),
                                      ),
                                    ),
                                    Text(
                                      'เริ่มต้นเพียง 49 บาท/เดือน',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.prompt(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF5E361A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // แท็กปุ่มลูกศรหมุน (.barn-toggle-tag)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFDF9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF452E1E), width: 2.0),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF452E1E),
                                offset: Offset(0, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedBuilder(
                              animation: _rotateAnimation,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _rotateAnimation.value,
                                  child: SvgPicture.asset(
                                    IconAssets.chevronDownConst,
                                    width: 15,
                                    height: 15,
                                    colorFilter: const ColorFilter.mode(
                                      Color(0xFF452E1E),
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 📜 ส่วนเนื้อหาเมื่อกางออก (Collapsible Interior Content)
                SizeTransition(
                  sizeFactor: _expandAnimation,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFFDF7),
                      border: Border(
                        top: BorderSide(color: Color(0xFF452E1E), width: 2.0),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // การ์ดสิทธิประโยชน์ 4 รายการ แบบ Compact Scanning
                        const _CozyPerkCard(
                          iconAsset: IconAssets.paletteConst,
                          title: 'ธีมและพาเลทสี',
                          value: 'ปลดล็อกทุกชนิด',
                        ),
                        const SizedBox(height: 6),
                        const _CozyPerkCard(
                          iconAsset: PerkAssets.homeDecorConst,
                          title: 'เพิ่มจำนวนของตกแต่งปฏิทิน',
                          value: '4 → 12 ชิ้น',
                        ),
                        const SizedBox(height: 6),
                        const _CozyPerkCard(
                          iconAsset: PerkAssets.calendarConst,
                          title: 'เพิ่มจำนวนปฏิทินที่สร้างได้',
                          value: '3 → 6 เล่ม',
                        ),
                        const SizedBox(height: 6),
                        const _CozyPerkCard(
                          iconAsset: PerkAssets.heartConst,
                          title: 'สนับสนุนผู้พัฒนา',
                          value: 'ขอบคุณค้าบ 💖',
                        ),

                        const SizedBox(height: 18),

                        // 🧋 ปุ่มแผนรายเดือน พร้อมสติกเกอร์ชานมไข่มุกเฉียง
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE07A5F),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    side: const BorderSide(
                                      color: Color(0xFF3A1C0B),
                                      width: 2.5,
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
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                    children: const [
                                      TextSpan(text: 'สมัครรายเดือน '),
                                      TextSpan(
                                        text: '69',
                                        style: TextStyle(
                                          decoration: TextDecoration.lineThrough,
                                          color: Colors.white70,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      TextSpan(text: ' 49 บาท'),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // สติกเกอร์ชานมไข่มุกวางเฉียงขอบล่างขวา
                            Positioned(
                              bottom: -10,
                              right: 14,
                              child: Transform.rotate(
                                angle: -0.02,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFDF9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFC85A3F),
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x33452E1E),
                                        offset: Offset(0, 2),
                                        blurRadius: 4,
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
                                        'ราคาเท่าชานมไข่มุกแค่ 1 แก้ว',
                                        style: GoogleFonts.prompt(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: const Color(0xFFC85A3F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // 📅 ปุ่มแผนรายปีสีครีม
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFFAF6EE),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            side: const BorderSide(color: Color(0xFF3A1C0B), width: 2.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFF3A1C0B),
                                  ),
                                  children: const [
                                    TextSpan(text: 'สมัครรายปี '),
                                    TextSpan(
                                      text: '690',
                                      style: TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.black45,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    TextSpan(text: ' 490 บาท'),
                                  ],
                                ),
                              ),
                              Text(
                                '(เฉลี่ยเพียง 40.8 บาท/เดือน)',
                                style: GoogleFonts.prompt(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF6E4930),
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
          ),
        ),
      ],
    );
  }
}

/// 📦 การ์ดสิทธิประโยชน์แถวสแกนง่าย (.cozy-perk-card)
class _CozyPerkCard extends StatelessWidget {
  final String iconAsset;
  final String title;
  final String value;

  const _CozyPerkCard({
    required this.iconAsset,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0D3C1), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF9),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: const Color(0xFF452E1E), width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF452E1E),
                        offset: Offset(0, 1),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      iconAsset,
                      width: 15,
                      height: 15,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFFD96B43),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.prompt(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF3E2919),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: GoogleFonts.prompt(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFC85A3F),
            ),
          ),
        ],
      ),
    );
  }
}
