import 'package:flutter/material.dart';
import '../../utils/color_utils.dart';

/// 🐱 คลาสเก็บโทเค็นของน้องแมวประจำแต่ละธีม
class CatMascotTokens {
  final String breed;
  final Color fur;
  final Color stripe;
  final Color innerEar;
  final Color nose;
  final Color eye;
  final Color blush;

  const CatMascotTokens({
    required this.breed,
    required this.fur,
    required this.stripe,
    required this.innerEar,
    required this.nose,
    required this.eye,
    required this.blush,
  });

  factory CatMascotTokens.fromMap(Map<String, dynamic> map) {
    return CatMascotTokens(
      breed: map['breed'] as String? ?? 'Cozy Cat',
      fur: ColorUtils.parse(map['fur'], fallback: const Color(0xFFF7A55C)),
      stripe: ColorUtils.parse(map['stripe'], fallback: const Color(0xFFD6732B)),
      innerEar: ColorUtils.parse(map['innerEar'], fallback: const Color(0xFFFFC5B8)),
      nose: ColorUtils.parse(map['nose'], fallback: const Color(0xFFE27357)),
      eye: ColorUtils.parse(map['eye'], fallback: const Color(0xFF382922)),
      blush: ColorUtils.parse(map['blush'], fallback: const Color(0x59FFA07A)),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'breed': breed,
      'fur': ColorUtils.toHex(fur),
      'stripe': ColorUtils.toHex(stripe),
      'innerEar': ColorUtils.toHex(innerEar),
      'nose': ColorUtils.toHex(nose),
      'eye': ColorUtils.toHex(eye),
      'blush': ColorUtils.toHex(blush),
    };
  }
}
