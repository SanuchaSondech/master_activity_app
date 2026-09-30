import 'package:flutter/material.dart';
import '../extensions/theme_context_x.dart';
import '../surfaces/surface_decorator.dart';

/// 🏛️ Universal Surface Container (ThemeSurface)
/// เรนเดอร์สไตล์พื้นผิว (Cozy Storybook, Glassmorphism, Neumorphism) อัตโนมัติตามธีมที่เลือก
/// โดยที่โค้ด UI ในหน้าจอต่างๆ ไม่ต้องเขียน if-else เช็กประเภทธีมเอง
class ThemeSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? customBackgroundColor;
  final VoidCallback? onTap;

  /// สวิตช์เปิด/ปิด BackdropFilter Blur ป้องกัน GPU โหลดหนักเมื่ออยู่ใน Scrollable View ยาวๆ
  final bool enableBackdropBlur;

  const ThemeSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.customBackgroundColor,
    this.onTap,
    this.enableBackdropBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.themeSkin;
    final palette = context.palette;
    final radius = borderRadius ?? BorderRadius.circular(16);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // เลือก Decorator ตามสไตล์พื้นผิวของสกิน
    final decorator = SurfaceDecorator.forStyle(skin.surfaceStyle);

    // 1. ตกแต่งพื้นผิว (ขอบ, เงา, สีพื้น)
    final decoration = decorator.buildDecoration(
      context: context,
      skin: skin,
      palette: palette,
      radius: radius,
      isDark: isDark,
      customBackgroundColor: customBackgroundColor,
    );

    // 2. ห่อหุ้มลูกด้วยเอฟเฟกต์เฉพาะตัว (เช่น เบลอกระจกฝ้า)
    final wrappedChild = decorator.buildSurfaceWrapper(
      context: context,
      child: child,
      skin: skin,
      palette: palette,
      radius: radius,
      isDark: isDark,
      enableBackdropBlur: enableBackdropBlur,
    );

    Widget container = Container(
      padding: padding,
      decoration: decoration,
      child: wrappedChild,
    );

    if (onTap != null) {
      container = InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: container,
      );
    }

    return container;
  }
}
