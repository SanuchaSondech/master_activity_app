# 🎬 Master Activity — Motion Design System & Technical Blueprint (v2.0 Production Ready)
> **สถาปัตยกรรมการออกแบบแอนิเมชันระดับพรีเมียมสำหรับ Flutter (Storybook & Tactile Motion)**  
> ครอบคลุม: หน้าล็อกอิน/รีเซ็ตรหัสผ่าน (`Auth`), หน้าปฏิทินหลัก (`Main Calendar`), ระบบโมดอลเกิดจากจุดกด (`Origin-Aware Morph`), และปุ่มมีชีวิต (`Alive Delight Buttons`)

---

## 🧭 1. ปรัชญาการเคลื่อนไหว (Motion Design Principles)

| หมวดแอนิเมชัน | สไตล์ & อารมณ์ | หลักการทางฟิสิกส์ (Physics) | วงรอบ / ความเร็ว |
| :--- | :--- | :--- | :--- |
| **1. Passive (Ambient Loops)** | **Cozy & Alive**<br>เนิบ ช้า สงบ ไม่แย่งสมาธิสายตา | `Curves.easeInOutSine`<br>การเคลื่อนไหวแบบ Sine Wave นุ่มนวล | 3.0 – 4.5 วินาที / รอบ |
| **2. Responsive (Tactile Motion)** | **Jelly-Bouncy**<br>ดึ๋งดั๋ง ยืดหยุ่น เหมือนสัมผัสเยลลี่ | `Curves.elasticOut` / `Cubic(0.34, 1.56, 0.64, 1.0)`<br>Squash & Stretch (Overshoot ~1.2) | 250 – 450 มิลลิวินาที |
| **3. Origin-Aware Transitions** | **macOS Genie / Bloom**<br>ขยายตัวจากจุดกำเนิด ยุบกลับที่เดิม | `RectTween` + `Curves.easeOutBack` (เปิด)<br>`Curves.easeInCubic` (ปิด) | 280 – 320 มิลลิวินาที |
| **4. Button Delight Climax** | **Text Absorption & Burst**<br>ข้อความมุดหายเข้าไอคอน ➔ ระเบิดประกายดาว | Sequenced Timeline: Slide (100ms) ➔<br>Absorb (100ms) ➔ Sparkle Burst (100ms) | 280 – 300 มิลลิวินาที |
| **5. Cross-Page Gate Transition** | **Storybook Gateway (ประตูเปิด)**<br>ก้าวข้ามธรณีประตูเข้าสู่ห้องปฏิทิน | `CustomTransitionPage` Zoom & Fade<br>ประตูเปิด ➔ กล้องซูมผ่านธรณีประตู | 600 มิลลิวินาที |

---

## 🎨 2. ระบบสีตามธีม (Dynamic Theme-Aware Motion Tokens)
> **กฎเหล็กทางวิศวกรรม:** **ห้าม Hardcode ค่าสี (เช่น `Color(0xFF4A3E37)`) ในแอนิเมชันโดยเด็ดขาด**  
> ทุกคอมโพเนนต์ต้องดึงสีจาก `context.colors` (`AppThemeColors`) เพื่อรองรับทั้ง Light, Sakura, Forest, และ Dark Theme ได้อย่างสมบูรณ์แบบ

| องค์ประกอบแอนิเมชัน | Token ใน `context.colors` | การใช้งานในแอนิเมชัน |
| :--- | :--- | :--- |
| เส้นขอบหมึก & เงาตกกระทบ | `colors.woodDark` หรือ `colors.border` | เส้นขอบโมดอล, เงาปุ่ม, ขอบไอคอน |
| คานไม้ & เฟอร์นิเจอร์ | `colors.woodWarm` หรือ `colors.shelfWood` | คานไม้ AppBar, ชายคา, ขาตั้งปฏิทิน |
| พื้นผิวการ์ด & ฐานโมดอล | `colors.surface` หรือ `colors.background` | ตัวแผ่นโมดอลที่ยืดขยายตัว |
| ปุ่มความสำเร็จ (Done Button) | `colors.success` (หรือ `colors.buttonPrimary`) | พื้นหลังปุ่ม Done |
| ประกายดาว (Sparkle Particles) | `colors.brassGold` หรือ `colors.accent` | สีของดาวจิ๋ว 4 แฉกที่ระเบิดออกจากไอคอน |
| เถาไอวี่ & ใบไม้ | `colors.secondary` (เขียว) | กิ่งเถาไอวี่ไหวตามลม |
| แมวส้ม & ไฮไลท์ | `colors.accent` / `colors.terracotta` | ลำตัวแมว, ปุ่มหัวใจ |

---

## ⚡ 3. สถาปัตยกรรมประหยัดพลังงาน 3 ระดับ (Auto-Pause Lifecycle)
> **กฎเหล็ก:** แอนิเมชันแบบ Passive Loop ทั้งหมด **ต้องหยุดทำงานทันทีเมื่อสายตามองไม่เห็น** เพื่อไม่ให้กิน CPU, GPU และแบตเตอรี่เครื่องโดยเปล่าประโยชน์

```mermaid
flowchart TD
    A["Passive Animation Loop (Ticker)"] --> B{"ระบบตรวจจับ 3 ระดับ"}
    B -->|"1. ผู้ใช้สลับแอป / ล็อกจอ"| C["AppLifecycleState != resumed ➔ animationController.stop()"]
    B -->|"2. เลื่อนพ้นจอ / Modal บัง"| D["VisibilityDetector (visibleFraction < 0.1) ➔ animationController.stop()"]
    B -->|"3. เปลี่ยนหน้า (Route Push)"| E["TickerMode(enabled: false) ➔ ระงับ VSync อัตโนมัติ"]
    
    C --> F["กลับมาหน้าจอ / ปลดล็อก / มองเห็น ➔ animationController.repeat(reverse: true)"]
    D --> F
    E --> F
```

### โค้ดแม่แบบสากลสำหรับ Dev (`LifecycleAwareTickerMixin`):
```dart
mixin AutoPauseAnimationMixin<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  late AnimationController ambientController;
  bool _isVisibleOnScreen = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isVisibleOnScreen && !ambientController.isAnimating) {
        ambientController.repeat(reverse: true);
      }
    } else {
      ambientController.stop(); // 🛑 พักทันทีเมื่อพับแอป
    }
  }

  void updateVisibility(double visibleFraction) {
    _isVisibleOnScreen = visibleFraction > 0.1;
    if (_isVisibleOnScreen) {
      if (!ambientController.isAnimating) ambientController.repeat(reverse: true);
    } else {
      ambientController.stop(); // 🛑 หยุดทันทีเมื่อมองไม่เห็น
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ambientController.dispose();
    super.dispose();
  }
}
```

---

## 🌟 4. ระบบโมดอลเกิดจากจุดที่กด (Origin-Aware Morphing Transition)
> **แรงบันดาลใจ:** คล้าย macOS Genie Effect / iOS App Store Card Expansion / Material Container Transform  
> **หลักการ:** โมดอลต้องไม่โผล่ลอยๆ จากความว่างเปล่า แต่ต้องระเบิดบานพุ่งออกมาจาก **พิกัดจริงของการ์ดหรือปุ่มที่ถูกแตะ** และเมื่อปิดต้อง **หดกลับไปซุกตัวที่ตำแหน่งเดิม**  
> **Dynamic Sizing:** ความสูงของโมดอล (`targetHeight`) ต้องยืดหยุ่นตามประเภทของโมดอล ไม่ Hardcode

### ตารางความสูงเป้าหมายของแต่ละโมดอล (Dynamic Target Heights)
| โมดอล | ไฟล์ Implementation | ความสูงแนะนำ (`targetHeight`) |
| :--- | :--- | :--- |
| **EventDetailCardModal (View Mode)** | `event_detail_card_modal.dart` | `330.0` dp (กะทัดรัด พอดีการ์ด) |
| **EventDetailCardModal (Edit Mode)** | `event_detail_card_modal.dart` | `490.0` dp (รองรับฟอร์มแก้ไข) |
| **CreateTodoModal** | `create_todo_modal.dart` | `440.0` dp (รองรับเลือกหมวด/เวลา) |
| **DiaryPostitModal** | `diary_postit_modal.dart` | `380.0` dp (แผ่นโพสต์อิทจัตุรัส) |
| **EditCalendarModal** | `edit_calendar_modal.dart` | `460.0` dp (จานสี + จัดการเล่ม) |

### โค้ดโครงสร้างสำหรับ Dev (`CozyMorphModalRoute.dart`):
```dart
class CozyMorphModalRoute<T> extends PageRoute<T> {
  final Rect sourceRect;
  final WidgetBuilder builder;
  final double? targetHeight; // ✅ รองรับ Dynamic Height ตามประเภทโมดอล

  CozyMorphModalRoute({
    required this.sourceRect,
    required this.builder,
    this.targetHeight,
  });

  @override
  bool get opaque => false;
  @override
  bool get barrierDismissible => true;
  @override
  Color? get barrierColor => Colors.black.withOpacity(0.45);
  @override
  String? get barrierLabel => 'Dismiss';
  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return builder(context);
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final screenSize = MediaQuery.of(context).size;
    final finalHeight = targetHeight ?? (screenSize.height * 0.65).clamp(320.0, 520.0);
    final targetRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height / 2),
      width: (screenSize.width * 0.90).clamp(300.0, 420.0),
      height: finalHeight,
    );

    // โค้งขยายตัวสไตล์สปริงนุ่ม (เปิด) และโค้งดูดกลับ (ปิด)
    final curve = animation.status == AnimationStatus.reverse
        ? Curves.easeInCubic
        : Curves.easeOutBack;

    final rectAnimation = RectTween(begin: sourceRect, end: targetRect).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    final radiusAnimation = Tween<double>(begin: 12.0, end: 22.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final currentRect = rectAnimation.value ?? targetRect;
        return Stack(
          children: [
            Positioned.fromRect(
              rect: currentRect,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radiusAnimation.value),
                child: Material(
                  color: Colors.transparent,
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
```

---

## 🔘 5. ระบบปุ่มมีชีวิต & ประกายดาวระเบิด (Alive Action Button & Sparkle Particles)
> **สมบูรณ์ 100% พร้อมโค้ด `_SparkleBurstPainter` วาดดาว 4 แฉกพุ่งกระจายรอบทิศ และรองรับ Theme Colors**

```
┌────────────────────────────────────────────────────────────────────────┐
│  สเตตัส 1: Normal & Focus State                                        │
│  • เส้นขอบ colors.woodDark เมื่อโฟกัสเกิด Inner Warm Glow นวลตา           │
├────────────────────────────────────────────────────────────────────────┤
│  สเตตัส 2: Pressing State (Squash & Stretch)                           │
│  • ขณะนิ้วสัมผัส ปุ่มยุบตัว scale: 0.94 และเงาล่างยุบแนบพื้นดิน              │
├────────────────────────────────────────────────────────────────────────┤
│  สเตตัส 3: Loading & Throttling State (เมื่อต้องรอประมวลผล DB/API)      │
│  • ปุ่มจะหดตัวเข้าสู่แกนกลางกลายเป็นเม็ดยาโค้งมน พร้อมวงล้อหมุนเนื้อไม้นุ่มๆ       │
│  • ล็อกไม่ให้กดย้ำซ้ำสอง (Double-Tap Prevention)                        │
├────────────────────────────────────────────────────────────────────────┤
│  สเตตัส 4: The "Done" Absorption Climax (~300ms Visual Reward)         │
│  1. [0 - 100ms] : ข้อความ "Done" สไลด์มุดหายเข้าไปในไอคอนเครื่องหมายถูก     │
│                   (Slide & Fade into Icon Matrix)                      │
│  2. [100 - 200ms]: ไอคอนติ๊กถูกดูดพลัง ยุบตัวนิดนึง แล้วเด้งพองโต           │
│                   (Elastic Scale 1.35x)                                │
│  3. [200 - 280ms]: ไอคอนระเบิดประกายดาวจิ๋ว 6 จุด พุ่งกระจายรอบทิศ          │
│                   (Sparkle Particle Burst) + HapticFeedback.mediumImpact│
│  4. [300ms+]    : เล่นจบ โมดอลจะหดร่างพุ่งกลับลงไปหาการ์ดเดิม (Reverse Morph) │
└────────────────────────────────────────────────────────────────────────┘
```

### โค้ดคอมโพเนนต์ปุ่มพร้อม Particle Burst ฉบับสมบูรณ์ (`CozyDelightButton.dart`):
```dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/base/app_theme_colors_extension.dart';

class CozyDelightButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color? backgroundColor;
  final Future<void> Function() onAction;

  const CozyDelightButton({
    super.key,
    required this.label,
    required this.icon,
    this.backgroundColor,
    required this.onAction,
  });

  @override
  State<CozyDelightButton> createState() => _CozyDelightButtonState();
}

class _CozyDelightButtonState extends State<CozyDelightButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    HapticFeedback.lightImpact();

    // เริ่มเล่นอนิเมชันดูดข้อความและระเบิดประกายดาว
    await _controller.forward();
    HapticFeedback.mediumImpact();

    // หน่วงดูอนิเมชันจบสวยงาม 100ms ก่อนเรียก Callback ดำเนินการ
    await Future.delayed(const Duration(milliseconds: 100));
    await widget.onAction();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final btnBg = widget.backgroundColor ?? colors.success;

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // 1. ตัวหนังสือสไลด์มุดหายเข้าไอคอน (Interval: 0.0 -> 0.35)
          final textOffset = Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-1.2, 0.0),
          ).animate(CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.35, curve: Curves.easeInBack),
          ));

          final textOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.30, curve: Curves.easeIn),
          ));

          // 2. ไอคอนเด้งโตรับพลัง (Interval: 0.25 -> 0.65)
          final iconScale = TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 30),
            TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.35), weight: 40),
            TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 30),
          ]).animate(CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.25, 0.65, curve: Curves.elasticOut),
          ));

          // 3. ค่าความคืบหน้าของดาวกระจาย (Interval: 0.60 -> 1.0)
          final burstProgress = CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.60, 1.0, curve: Curves.easeOutQuad),
          ).value;

          return CustomPaint(
            painter: _SparkleBurstPainter(
              progress: burstProgress,
              sparkleColor: colors.brassGold,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: btnBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.woodDark, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: colors.woodDark,
                    offset: const Offset(0, 2.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: iconScale.value,
                    child: Icon(widget.icon, color: Colors.white, size: 17),
                  ),
                  ClipRect(
                    child: SlideTransition(
                      position: textOffset,
                      child: FadeTransition(
                        opacity: textOpacity,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            widget.label,
                            style: const TextStyle(
                              fontFamily: 'Prompt',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 🌟 Painter วาดดาว 4 แฉก 6 จุดระเบิดกระจายรอบทิศ
class _SparkleBurstPainter extends CustomPainter {
  final double progress;
  final Color sparkleColor;

  _SparkleBurstPainter({
    required this.progress,
    required this.sparkleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final paint = Paint()
      ..color = sparkleColor.withOpacity((1.0 - progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final center = Offset(24, size.height / 2); // จุดกึ่งกลางไอคอนซ้าย
    final maxDistance = 28.0;
    final currentDistance = progress * maxDistance;
    final starSize = (1.0 - progress) * 4.5;

    // ยิงประกายดาวออก 6 ทิศทาง (มุม 60, 120, 180, 240, 300, 360 องศา)
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * (math.pi / 180);
      final px = center.dx + math.cos(angle) * currentDistance;
      final py = center.dy + math.sin(angle) * currentDistance;

      // วาดดาว 4 แฉก (Diamond Star Path)
      final path = Path()
        ..moveTo(px, py - starSize)
        ..lineTo(px + starSize * 0.35, py - starSize * 0.35)
        ..lineTo(px + starSize, py)
        ..lineTo(px + starSize * 0.35, py + starSize * 0.35)
        ..lineTo(px, py + starSize)
        ..lineTo(px - starSize * 0.35, py + starSize * 0.35)
        ..lineTo(px - starSize, py)
        ..lineTo(px - starSize * 0.35, py - starSize * 0.35)
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.sparkleColor != sparkleColor;
  }
}
```

---

## 🏰 6. สเปกหน้าล็อกอิน & รีเซ็ตรหัสผ่าน (Auth Motion Suite)

### 🌿 6.1 หน้าล็อกอิน (`login_view.dart` & `castle_auth_form.dart`)
1. **Passive Loops**:
   - **แมวระเบียง (`castle_cat_mascot.dart`):** ลำตัวหายใจเข้าออก (`scaleY: 1.0 -> 0.93`, 3.4s) + หางแกว่งมุม `-8°` ถึง `+12°` (4.0s)
   - **คบเพลิงไฟสองข้าง:** ประกายไฟเรืองแสง Opacity `0.85 -> 1.0` และ Scale `0.96 -> 1.05` (1.2s)
2. **Responsive Motion**:
   - **สวิชต์เยลลี่ (Login / Signup):** เลื่อนสลับแบบ Elastic Overshoot (`Cubic(0.34, 1.56, 0.64, 1.0)`, 350ms) + กล่องหดยืด
   - **แมว Peekaboo:** ตอนแตะฟิลด์ Password เอาอุ้งเท้าขึ้นมาปิดตา (`Curves.backOut`, 280ms) และแง้มตาเมื่อแตะปุ่มดูลูกตา
   - **ปุ่มยืนยัน Auth:** ขณะกด Submit ยุบเป็นหลอดหมุน (Throttling) เมื่อผ่าน ประตูปราสาทเปิดออก 3D

### 🕊️ 6.2 หน้ารีเซ็ตรหัสผ่าน (`reset_password_view.dart`)
1. **Passive Loop**:
   - **นกพิราบนกฮูกส่งสารบนยอดหอคอยปราสาท:** ตัวนกเอียงคอมองซ้าย-ขวาช้าๆ ทุก 5 วินาที พร้อมขนปีกขยับเบาๆ ตามลม
2. **Responsive Motion**:
   - เมื่อแตะปุ่ม **"ส่งคำขอรีเซ็ตรหัสผ่าน"**:
     - ตัวปุ่มจะพับม้วนตัวกลายเป็น **ซองจดหมายติดปีกบิน** (`Curves.easeInOutBack`, 250ms)
     - ซองจดหมายร่อนเฉียงขึ้นมุมขวาบนพ้นจอไปพร้อมประกายฝุ่นผงวิเศษ (Duration: 400ms)
     - ปรากฏ Dialog แจ้งเตือนแบบ Storybook เด้งขึ้นมาตรงกลาง

### 🚪 6.3 การเปลี่ยนหน้าระหว่าง Login ➔ Calendar (`go_router` Gateway Transition)
```dart
/// นิยาม Page Transition สำหรับ go_router เมื่อ Auth สำเร็จ
CustomTransitionPage<void> buildCastleGatewayTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 600),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // 1. ซูมผ่านประตู (Scale 0.94 -> 1.0)
      final scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      // 2. ปรับแสงสว่างนวลตาต้อนรับเข้าห้อง
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeIn),
      );

      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: child,
        ),
      );
    },
  );
}
```

---

## 🪵 7. หน้าปฏิทินหลัก (Main Calendar Workspace)

### 🌿 7.1 Passive Animations
1. **น้องแมวคานไม้ (`rustic_log_appbar.dart`):** ลำตัวหายใจเข้าออก (`scaleY: 1.0 -> 0.91`, 3.2s) + หูกระดิกทุก 8-10 วินาที
2. **เถาไอวี่ริมคานไม้:** ไกวตามลมเนิบๆ (`rotate -2.5° -> +2.5°`, 4.8s)

### 👆 7.2 Responsive Motion
1. **การเลื่อนแท็บ To-Do ดึ๋งๆ (`calendar_details_section.dart`):** ลากแถบงานแล้วยืดหยุ่นสไตล์เยลลี่ เมื่อปล่อยนิ้วดีดกลับด้วย `SpringSimulation(m:1, k:180, d:14)`
2. **ปฏิทินจิ๋วบนหิ้งไม้ (`calendar_shelf.dart`):** แตะแล้วแผ่นปฏิทินพลิก 3D Flipbook โค้งลงมาพร้อมเงาบนแท่นรอง (280ms)
3. **แตะน้องแมวบน AppBar:** แมวสะดุ้งตัวขยาย (`scale 1.12`), หูกระดิกดุ๊กดิ๊ก และมีหัวใจลอยขึ้น

---

## 🗑️ 8. ระบบลากทิ้งถังขยะ & ผืนผ้าใบ Focus Canvas (Drag-to-Trash & Canvas Motion)
> **ปัญหาเดิม:** ถังขยะเปลี่ยนแค่ข้อความกับไอคอนนิ่งๆ ไม่มีมิติและไร้ชีวิตชีวา  
> **พฤติกรรมใหม่:** เมื่อลากชิ้นส่วนเข้ามาใกล้ ปากถังขยะจะ **อ้าฝาเปิดออกรับชิ้นส่วนแบบมีแรงดูด** และเมื่อปล่อยทิ้ง **ฝาจะกระแทกปิดลงอย่างหนักแน่นพร้อมกลุ่มควันกระจายรอบปากถัง**

### 🌿 8.1 วงจรแอนิเมชันถังขยะ (`FocusToolboxDropTray.dart`)
1. **เมื่อเริ่มลากชิ้นส่วน (Start Drag):**
   - ถาดเครื่องมือเปลี่ยนเป็นแถบถังขยะสีแดงอ่อน (`Color(0xFFFFF0F0)`) ภายใน 200ms
2. **เมื่อลากเข้าสู่เขตถังขยะ (`isHovered == true`):**
   - **ฝาถังขยะ (Lid):** หมุนเปิดเอียงตามบานพับซ้ายมุม `-28°` (`Transform.rotate(angle: -0.48 rad, alignment: Alignment.bottomLeft)`) ด้วย `Curves.elasticOut` (180ms)
   - **ตัวถังขยะ (Body):** ขยายขนาดเล็กน้อย (`scale: 1.15`) พร้อมขอบเรืองแสงสีแดงเข้ม
   - **ชิ้นส่วนที่ถูกลาก:** ย่อขนาดลงสู่ `0.85` และเอียงตัว `12°` ดั่งถูกแรงลมดูดเข้าหาปากถัง
   - สั่นเตือน: `HapticFeedback.selectionClick()`
3. **เมื่อปล่อยชิ้นส่วนลงถังขยะ (Drop to Delete):**
   - ชิ้นส่วนหมุนควงและหดตัววูบหายลงสู่ก้นถัง (`Scale 0.85 -> 0.0`, 100ms)
   - **ฝาถังขยะกระแทกปิดทันที:** ฝาหมุนกลับมาปิดที่มุม `0.0°` ด้วยฟิสิกส์ `Curves.bounceOut` (140ms) มีแรงสะเทือนกระดอนเล็กน้อย
   - **กลุ่มควันฝุ่นกระจาย (Dust Puff Burst):** มีกลุ่มควันสีขาวจาง 4-5 หย่อมพุ่งกระจายออกจากขอบปากถังขยะ (`Radius 0 -> 24px, Opacity 1.0 -> 0.0`, 220ms)
   - สั่นยืนยันความหนักแน่น: `HapticFeedback.heavyImpact()`
4. **เมื่อลากออกจากถังโดยไม่ทิ้ง (`isHovered == false`):**
   - ฝาถังขยะหมุนพับปิดลงนุ่มนวล (`Curves.easeOutQuad`, 160ms) ไร้ควันและไร้แรงกระแทก

### โค้ดคอมโพเนนต์ถังขยะเปิดฝาพร้อมควันสำหรับ Dev (`FocusToolboxDropTray.dart`):
```dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedTrashBinIcon extends StatelessWidget {
  final bool isHovered;
  final double lidOpenAngle; // 0.0 (ปิด) -> -0.48 (เปิดอ้า 28 องศา)
  final double dustProgress;

  const AnimatedTrashBinIcon({
    super.key,
    required this.isHovered,
    this.lidOpenAngle = 0.0,
    this.dustProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DustPuffPainter(progress: dustProgress),
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. ตัวถังขยะด้านล่าง (Trash Body)
            Positioned(
              bottom: 4,
              child: Icon(
                Icons.delete_outline_rounded,
                size: 38,
                color: isHovered ? const Color(0xFFD32F2F) : const Color(0xFFE57373),
              ),
            ),
            // 2. ฝาถังขยะหมุนเปิดตามบานพับซ้ายล่าง (Trash Lid Pivot)
            Positioned(
              top: 4,
              left: 8,
              child: Transform.rotate(
                angle: lidOpenAngle,
                alignment: Alignment.bottomLeft,
                child: Container(
                  width: 32,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isHovered ? const Color(0xFFD32F2F) : const Color(0xFFE57373),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 💨 Painter วาดกลุ่มควันฝุ่นกระจายเมื่อฝาถังกระแทกปิด
class _DustPuffPainter extends CustomPainter {
  final double progress;

  _DustPuffPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final paint = Paint()
      ..color = Colors.white.withOpacity((1.0 - progress) * 0.75)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height * 0.35);
    final distance = progress * 24.0;
    final puffRadius = (1.0 - progress) * 5.0;

    // ควันพุ่งออก 5 ทิศทาง
    for (int i = 0; i < 5; i++) {
      final angle = (i * 45 - 90) * (math.pi / 180);
      final px = center.dx + math.cos(angle) * distance;
      final py = center.dy + math.sin(angle) * (distance * 0.6);
      canvas.drawCircle(Offset(px, py), puffRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DustPuffPainter oldDelegate) => oldDelegate.progress != progress;
}
```

### 🌿 8.2 กฎเหล็ก Z-Index และการหยิบวางชิ้นส่วนบนผืนผ้าใบ (`calendar_diary_focus_view.dart` & `focus_canvas_element_item.dart`)
> ⚠️ **ข้อผิดพลาดสำคัญที่ต้องแก้ไข (Critical Dev Action):**  
> ปัจจุบันการแตะ (Tap) หรือการพิมพ์ข้อความลงบนแผ่นโน้ตทำให้แผ่นโน้ตกระโดดขึ้นมาอยู่เลเยอร์บนสุด (`_bringToFront`) ซึ่งไม่ถูกต้อง ทำให้แผ่นโน้ตลอยขึ้นมาทับหมุดปักหรือสติกเกอร์ที่ผู้ใช้วางทับไว้  
> 
> **กฎเหล็กสถาปัตยกรรม Z-Index (Z-Index Hierarchy Rule):**
> 1. **การแตะเพื่อพิมพ์หรือเลือก (Tap to Select/Edit):** **ห้ามเรียก `_bringToFront` โดยเด็ดขาด!** ให้ทำหน้าที่เฉพาะโฟกัสคีย์บอร์ดและเปลี่ยนสถานะ `_selectedElementId` เท่านั้น ลำดับเลเยอร์ของชิ้นส่วนใน Stack ต้องคงที่เดิม 100%
> 2. **การยกขึ้นสู่เลเยอร์บนสุด (Bring to Front):** **อนุญาตให้เกิดขึ้นได้เฉพาะตอน "กดค้างเพื่อลาก" (Long-Press to Drag ในฟังก์ชัน `_handleDragStart`) เท่านั้น!**

1. **เมื่อกดค้างยกชิ้นส่วนเพื่อลาก (Long-Press Lift to Drag):**
   - ชิ้นส่วนจะถูกยกขึ้นมาอยู่เลเยอร์บนสุด (Z-Index Top) ผ่าน `_bringToFront(elementId)`
   - เงาตกกระทบขยายตัวลอยสูงทันที (`blurRadius: 4 -> 16, offset: (0, 3) -> (0, 12)`)
   - ขนาดขยายตัว `1.08x` และเอียงตัว `3.5°` ให้สัมผัสเสมือนใช้นิ้วมือหนีบแผ่นกระดาษขึ้นมาจากโต๊ะจริง
2. **เมื่อปักหมุดหรือแปะสติกเกอร์ลงผ้าใบ (Drop & Stick):**
   - วางลงบนผ้าใบด้วยแรงดีด Squash & Stretch (`scale 1.08 -> 0.94 -> 1.0`, 180ms)
   - หากเป็นหมุดปัก (Pin): มีระลอกคลื่นกระแทก 2 วง (Impact Rings) จางขยายออกจากจุดปักกระดาษ
3. **การลอกสติกเกอร์ออกจากถาด (`focus_toolbox_palette.dart`):**
   - เมื่อแตะลากสติกเกอร์ มุมขวาล่างของสติกเกอร์จะม้วนพับขึ้น (Corner Peel Curl) ก่อนลอยขึ้นจากถาด

---

## 🗂️ 9. ตารางสำรวจไฟล์จริงในระบบ (Accurate Inventory & Motion Mapping)

| ไฟล์จริงในโปรเจกต์ (Accurate Path) | ปุ่ม / จุดโต้ตอบ | พฤติกรรม Motion สเปก |
| :--- | :--- | :--- |
| `lib/core/widgets/event_modal/event_detail_display.dart` | • ปุ่ม **Done / Undo**<br>• ปุ่ม **แก้ไข** | • **Done:** ใช้ `CozyDelightButton` ตัวหนังสือสไลด์เข้าไอคอน ➔ ดาวระเบิด ➔ โมดอลหุบกลับที่เดิม<br>• **แก้ไข:** พลิกการ์ด 3D แกน Y สลับเป็นฟอร์มแก้ไข |
| `lib/features/calendar/presentation/widgets/event_detail_card_modal.dart` | • การเปิดดูการ์ดกิจกรรม | • เรียก `CozyMorphModalRoute` โดยส่ง `sourceRect` จาก To-Do Card ล่างจอ พุ่งบานออกสู่กึ่งกลางจอ |
| `lib/core/widgets/calendar_details/calendar_details_header.dart` | • ปุ่ม **+ เพิ่ม** | • ไอคอนหมุน 45 องศาเป็นกากบาทชั่วขณะ พร้อมขยายเปิด `CreateTodoModal` ออกจากพิกัดปุ่ม |
| `lib/features/calendar/presentation/widgets/create_todo_modal.dart` | • ปุ่ม **บันทึกกิจกรรม**<br>• ชิปเลือกสี/หมวด | • ปุ่มหดตัวเป็นหมุดปักจมลงกระดาษ พร้อมสั่น `lightImpact` ก่อนโมดอลหดตัวกลับ |
| `lib/features/calendar/presentation/widgets/calendar_details_section.dart` | • รายการการ์ด To-Do | • ลากเลื่อนแบบ Elastic Resistance และจับพิกัด `localToGlobal` เมื่อผู้ใช้แตะการ์ด |
| `lib/core/widgets/focus_toolbox/focus_toolbox_drop_tray.dart` | • ถาดถังขยะลบชิ้นส่วน | • **ฝาถังขยะเปิดอ้า 28° เมื่อลากเข้าใกล้ + กระแทกปิดพร้อมควันระเบิดเมื่อปล่อยทิ้ง** |
| `lib/core/widgets/master_calendar/focus_canvas/focus_canvas_element_item.dart` | • แผ่นโพสต์อิท/หมุด/สติกเกอร์ | • กดค้างยกตัวลอย เงาขยาย เอียง 3.5° + ปักหมุดมีคลื่นกระแทกจางหาย |
| `lib/core/widgets/focus_toolbox/focus_toolbox_palette.dart` | • ชิ้นส่วนในพาเล็ต | • สติกเกอร์ม้วนพับมุม (Corner Peel) เมื่อเริ่มหยิบ |
| `lib/features/calendar/presentation/widgets/diary_postit_modal.dart` | • หมุดปัก & บันทึก | • หมุดปักเด้งกระดอนลงมาปักกระดาษโพสต์อิทพร้อมแรงสั่นสะบัด |
| `lib/features/calendar/presentation/widgets/edit_calendar_modal.dart` | • บันทึกเล่ม / ลบ | • ปุ่มหดเป็นหลอดรอผลบันทึก พร้อมแจ้งเตือนแผ่นปฏิทินบนหิ้งขยับ |
| `lib/features/auth/presentation/views/login_view.dart` | • สลับแท็บ / ส่งฟอร์ม | • สวิชต์เยลลี่สลับหน้า + ปราสาทเปิดประตู 3D |
| `lib/features/auth/presentation/views/reset_password_view.dart` | • ปุ่มส่งคำขอรีเซ็ต | • ปุ่มพับเป็นซองจดหมายติดปีกบินทะยานออกนอกจอ |
| `lib/features/calendar/presentation/widgets/rustic_log_appbar.dart` | • โปรไฟล์ & น้องแมว | • แมวกระดิกหูเมื่อแตะ + โปรไฟล์ยุบตัวเด้งนุ่ม |

---

## 📊 10. ตารางสรุปค่าทางเทคนิคสำหรับ Developer (Cheat Sheet)

| องค์ประกอบ | Controller Type | Duration | Curve / Physics | Haptics | Theme Token |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Trash Bin Lid Open** | Triggered | `180ms` | `Curves.elasticOut` (-28°) | `selectionClick` | `Color(0xFFD32F2F)` |
| **Trash Bin Lid Slam** | Triggered | `140ms` | `Curves.bounceOut` (0°) | `heavyImpact` | `Color(0xFFD32F2F)` |
| **Trash Dust Puff** | Triggered | `220ms` | `Curves.easeOutQuad` | - | `Colors.white` |
| **Canvas Element Lift** | Gesture | `150ms` | `Scale 1.08x, Tilt 3.5°` | `lightImpact` | `colors.woodDark` |
| **Canvas Pin Impact** | Triggered | `200ms` | Ripple Expansion | `mediumImpact` | `colors.accent` |
| **Origin Morph (Open)** | PageRoute | `300ms` | `Curves.easeOutBack` | `lightImpact` | `colors.surface` |
| **Origin Morph (Close)** | PageRoute | `260ms` | `Curves.easeInCubic` | `selectionClick` | `colors.surface` |
| **"Done" Climax Sequence** | Timeline | `320ms` | Slide(35%) + Scale(40%) + Burst(25%) | `mediumImpact` | `colors.brassGold` |
| **Cat Breathing (ทุกลูป)** | Ambient Loop | `3200ms` | `Curves.easeInOutSine` | - | `colors.accent` |
| **Balcony Tail Sway** | Ambient Loop | `4000ms` | `Curves.easeInOut` | - | `colors.woodDark` |
| **Ivy Breeze** | Ambient Loop | `4800ms` | `Curves.easeInOutSine` | - | `colors.secondary` |
| **Auth Tab Switch** | Triggered | `350ms` | `Cubic(0.34, 1.56, 0.64, 1.0)` | `lightImpact` | `colors.woodWarm` |
| **Castle Gateway Transition** | Page Route | `600ms` | `Curves.easeOutCubic` | - | `colors.wallPaper` |
| **Reset Password Mail Fly** | Triggered | `400ms` | `Curves.easeInOutBack` | `mediumImpact` | `colors.primary` |

---

## 🛡️ 11. กฎการตรวจสอบคุณภาพ (Quality Gates)
1. **Zero Hardcoded Colors**: ทุกสีต้องอ้างอิงผ่าน `context.colors` เท่านั้น
2. **Zero Emojis in Code**: ใช้เฉพาะ Vector Path, SvgPicture, หรือ Icon Data
3. **Origin Rect Required**: ทุกโมดอลต้องรับ `sourceRect` ผ่าน `(renderBox.localToGlobal(Offset.zero) & renderBox.size)` ห้ามเปิดลอยๆ
4. **Visibility & Ticker Enforced**: ทุก Ambient Loop ต้องมี `AutoPauseAnimationMixin`
5. **No Frame Drops (60/120 FPS)**: งานแอนิเมชันต้องประมวลผลบน GPU เลเยอร์ด้วย `Transform`, `Opacity`, หรือ `CustomPainter` เท่านั้น
