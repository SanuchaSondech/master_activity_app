import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/extensions/theme_context_x.dart';
import 'painters/cottage_decor_painters.dart';

/// 🚪 Lego Component: Romanesque Castle Portal & Double Door Action Button
/// Features arched oak frame, double wooden door leaves, forged iron strap hinges,
/// decorative brass push-plate, keystone arch crown, and dynamic Key/Wand icon.
class CastleDoorSection extends StatefulWidget {
  final Color primary;
  final Color dark;
  final bool isSignUp;
  final bool isLoading;
  final VoidCallback onSubmit;

  const CastleDoorSection({
    super.key,
    required this.primary,
    required this.dark,
    required this.isSignUp,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  State<CastleDoorSection> createState() => _CastleDoorSectionState();
}

class _CastleDoorSectionState extends State<CastleDoorSection> {
  bool _isDoorPressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Outer Arch Frame (Honey Oak Timber)
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: palette.woodWarm,
            border: Border.all(color: palette.woodDark, width: 2.5),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(36),
              topRight: Radius.circular(36),
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: palette.woodDark,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.only(left: 5, right: 5, top: 5, bottom: 0),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isDoorPressed = true),
            onTapUp: (_) {
              setState(() => _isDoorPressed = false);
              if (!widget.isLoading) widget.onSubmit();
            },
            onTapCancel: () => setState(() => _isDoorPressed = false),
            child: Transform.translate(
              offset: Offset(0, _isDoorPressed ? 3.0 : 0.0),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      widget.primary.withValues(alpha: 0.92),
                      widget.primary,
                      widget.dark,
                    ],
                  ),
                  border: Border(
                    top: BorderSide(color: palette.woodDark, width: 2),
                    left: BorderSide(color: palette.woodDark, width: 2),
                    right: BorderSide(color: palette.woodDark, width: 2),
                    bottom: BorderSide.none,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                    bottomLeft: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Vertical Wood Planks Seams
                    Positioned.fill(
                      child: CustomPaint(
                        painter: DoorPlanksPainter(doorPlanks: palette.doorPlanks),
                      ),
                    ),

                    // Center Seam of Double Leaves
                    Positioned.fill(
                      child: Center(
                        child: Container(width: 2.5, color: palette.woodDark),
                      ),
                    ),

                    // 4 Medieval Forged Iron Strap Hinges
                    Positioned(top: 16, left: 4, child: IronHingeStrap(color: palette.woodDark)),
                    Positioned(bottom: 12, left: 4, child: IronHingeStrap(color: palette.woodDark)),
                    Positioned(top: 16, right: 4, child: IronHingeStrap(color: palette.woodDark)),
                    Positioned(bottom: 12, right: 4, child: IronHingeStrap(color: palette.woodDark)),

                    // 🏷️ Inlaid Brass Push-Plate
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [palette.wallPaper, palette.butterToast],
                        ),
                        border: Border.all(color: palette.woodDark, width: 2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: palette.woodDark,
                            offset: Offset(0, _isDoorPressed ? 1.0 : 2.5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // 4 Corner Brass Rivets
                          Positioned(
                            top: -3.5,
                            left: -14,
                            child: PlateRivet(
                              rivetColor: palette.brassGold,
                              borderColor: palette.woodDark,
                            ),
                          ),
                          Positioned(
                            top: -3.5,
                            right: -14,
                            child: PlateRivet(
                              rivetColor: palette.brassGold,
                              borderColor: palette.woodDark,
                            ),
                          ),
                          Positioned(
                            bottom: -3.5,
                            left: -14,
                            child: PlateRivet(
                              rivetColor: palette.brassGold,
                              borderColor: palette.woodDark,
                            ),
                          ),
                          Positioned(
                            bottom: -3.5,
                            right: -14,
                            child: PlateRivet(
                              rivetColor: palette.brassGold,
                              borderColor: palette.woodDark,
                            ),
                          ),

                          // Button Content (Key Icon & Label)
                          widget.isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(palette.woodDark),
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FaIcon(
                                      widget.isSignUp
                                          ? FontAwesomeIcons.wandMagicSparkles
                                          : FontAwesomeIcons.key,
                                      size: 14,
                                      color: widget.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          widget.isSignUp
                                              ? 'เปิดประตูสร้างบัญชีใหม่'
                                              : 'เปิดประตูเข้าสู่ระบบ',
                                          style: GoogleFonts.prompt(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: palette.woodDark,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Keystone atop Arch Top
        Positioned(
          top: -6,
          child: Container(
            width: 24,
            height: 10,
            decoration: BoxDecoration(
              color: palette.woodFrame,
              border: Border.all(color: palette.woodDark, width: 2),
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                  color: palette.woodDark.withValues(alpha: 0.2),
                  offset: const Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
