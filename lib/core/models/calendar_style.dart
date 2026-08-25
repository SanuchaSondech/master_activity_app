import '../utils/app_assets.dart';

/// 📅 โมเดล/สไตล์แม่แบบของปฏิทิน (Template Registry)
/// สามารถเพิ่มดีไซน์ใหม่ได้ง่าย ๆ โดยประกาศเพิ่มที่นี่เพียงจุดเดียว
enum CalendarStyle {
  /// แบบที่ 1: ปฏิทินจิ๋วมีห่วงสปริง (สีเริ่มต้น #F6A68A)
  basic1(
    id: 'basic_1',
    name: 'สปริงตั้งโต๊ะ',
    svgAsset: AppAssets.basic1Svg,
    defaultHeaderHex: '#F6A68A',
    defaultStand: AppAssets.wooden1Svg,
  ),

  /// แบบที่ 2: ปฏิทินจิ๋วแบบแขวนผนัง/มีรู (สีเริ่มต้น #A3C9A8)
  basic2(
    id: 'basic_2',
    name: 'แขวนผนัง',
    svgAsset: AppAssets.basic2Svg,
    defaultHeaderHex: '#A3C9A8',
    defaultStand: AppAssets.wooden1Svg,
  );

  final String id;
  final String name;
  final String svgAsset;
  final String defaultHeaderHex;
  final String? defaultStand;

  const CalendarStyle({
    required this.id,
    required this.name,
    required this.svgAsset,
    required this.defaultHeaderHex,
    this.defaultStand,
  });
}
