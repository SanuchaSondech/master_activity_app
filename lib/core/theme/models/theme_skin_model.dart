import 'surface_style_type.dart';
import 'unlock_type.dart';

/// 🐱 คลาสข้อมูลชุดมาสคอตประจำธีม (Mascot Assets)
class MascotAssets {
  final String icon;
  final String appBarSleeping;
  final String shelfSleeping;
  final String pawsSticker;

  const MascotAssets({
    required this.icon,
    required this.appBarSleeping,
    required this.shelfSleeping,
    required this.pawsSticker,
  });

  factory MascotAssets.fromMap(Map<String, dynamic>? map) {
    const defaultMascot = 'assets/svg/icons/theme_cat.svg';
    const defaultSleeping = 'assets/svg/appbar/sleeping_cat.svg';
    const defaultShelfSleeping = 'assets/svg/shelf/long_sleeping_cat.svg';
    const defaultPaws = 'assets/svg/stickers/cat.svg';

    if (map == null) {
      return const MascotAssets(
        icon: defaultMascot,
        appBarSleeping: defaultSleeping,
        shelfSleeping: defaultShelfSleeping,
        pawsSticker: defaultPaws,
      );
    }

    return MascotAssets(
      icon: (map['icon'] as String?)?.isNotEmpty == true
          ? map['icon'] as String
          : defaultMascot,
      appBarSleeping: (map['appBarSleeping'] as String?)?.isNotEmpty == true
          ? map['appBarSleeping'] as String
          : defaultSleeping,
      shelfSleeping: (map['shelfSleeping'] as String?)?.isNotEmpty == true
          ? map['shelfSleeping'] as String
          : defaultShelfSleeping,
      pawsSticker: (map['pawsSticker'] as String?)?.isNotEmpty == true
          ? map['pawsSticker'] as String
          : defaultPaws,
    );
  }
}

/// 🪵 คลาสข้อมูลเท็กเจอร์และองค์ประกอบพื้นผิวประจำธีม (Texture Assets)
class TextureAssets {
  final String shelfWood;
  final String hangingRope;
  final String woodGrain;
  final String ivyBranch;

  const TextureAssets({
    required this.shelfWood,
    required this.hangingRope,
    required this.woodGrain,
    required this.ivyBranch,
  });

  factory TextureAssets.fromMap(Map<String, dynamic>? map) {
    const defaultShelf = 'assets/svg/shelf/wood.svg';
    const defaultRope = 'assets/svg/shelf/hanging_rope.svg';
    const defaultWoodGrain = 'assets/svg/appbar/wood_grain.svg';
    const defaultIvy = 'assets/svg/appbar/ivy_branch.svg';

    if (map == null) {
      return const TextureAssets(
        shelfWood: defaultShelf,
        hangingRope: defaultRope,
        woodGrain: defaultWoodGrain,
        ivyBranch: defaultIvy,
      );
    }

    return TextureAssets(
      shelfWood: (map['shelfWood'] as String?)?.isNotEmpty == true
          ? map['shelfWood'] as String
          : defaultShelf,
      hangingRope: (map['hangingRope'] as String?)?.isNotEmpty == true
          ? map['hangingRope'] as String
          : defaultRope,
      woodGrain: (map['woodGrain'] as String?)?.isNotEmpty == true
          ? map['woodGrain'] as String
          : defaultWoodGrain,
      ivyBranch: (map['ivyBranch'] as String?)?.isNotEmpty == true
          ? map['ivyBranch'] as String
          : defaultIvy,
    );
  }
}

/// ⚙️ คอนฟิกการเรนเดอร์พื้นผิว (Surface Configuration)
class SurfaceConfig {
  final double blurSigma;
  final double surfaceOpacity;
  final double borderWidth;
  final bool hasWoodTexture;
  final double elevationDepth;

  const SurfaceConfig({
    this.blurSigma = 0.0,
    this.surfaceOpacity = 1.0,
    this.borderWidth = 2.0,
    this.hasWoodTexture = true,
    this.elevationDepth = 4.0,
  });

  factory SurfaceConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SurfaceConfig();
    return SurfaceConfig(
      blurSigma: (map['blurSigma'] as num?)?.toDouble() ?? 0.0,
      surfaceOpacity: (map['surfaceOpacity'] as num?)?.toDouble() ?? 1.0,
      borderWidth: (map['borderWidth'] as num?)?.toDouble() ?? 2.0,
      hasWoodTexture: map['hasWoodTexture'] as bool? ?? true,
      elevationDepth: (map['elevationDepth'] as num?)?.toDouble() ?? 4.0,
    );
  }
}

/// 🎭 โมเดลสกินและธีมด้านภาพ (Theme Skin Model - Visual & Mascots)
class ThemeSkinModel {
  final String key;
  final String name;
  final String icon;
  final UnlockType unlockType;
  final bool isUnlocked;
  final SurfaceStyleType surfaceStyle;
  final MascotAssets mascot;
  final TextureAssets textures;
  final SurfaceConfig surfaceConfig;

  const ThemeSkinModel({
    required this.key,
    required this.name,
    required this.icon,
    required this.unlockType,
    required this.isUnlocked,
    required this.surfaceStyle,
    required this.mascot,
    required this.textures,
    required this.surfaceConfig,
  });

  /// Default Fallback Theme Skin (แมวเหมียว Cozy Storybook)
  factory ThemeSkinModel.defaultCat() {
    return ThemeSkinModel(
      key: 'cat',
      name: 'แมวเหมียว',
      icon: 'assets/svg/icons/theme_cat.svg',
      unlockType: UnlockType.free,
      isUnlocked: true,
      surfaceStyle: SurfaceStyleType.cozyStorybook,
      mascot: MascotAssets.fromMap(null),
      textures: TextureAssets.fromMap(null),
      surfaceConfig: const SurfaceConfig(),
    );
  }

  factory ThemeSkinModel.fromMap(Map<String, dynamic> map) {
    return ThemeSkinModel(
      key: map['key'] as String? ?? 'cat',
      name: map['name'] as String? ?? 'แมวเหมียว',
      icon: map['icon'] as String? ?? 'assets/svg/icons/theme_cat.svg',
      unlockType: UnlockType.fromString(map['unlockType'] as String?),
      isUnlocked: map['isUnlocked'] as bool? ?? true,
      surfaceStyle: SurfaceStyleType.fromString(map['surfaceStyle'] as String?),
      mascot: MascotAssets.fromMap(map['mascot'] as Map<String, dynamic>?),
      textures: TextureAssets.fromMap(map['textures'] as Map<String, dynamic>?),
      surfaceConfig: SurfaceConfig.fromMap(map['surfaceConfig'] as Map<String, dynamic>?),
    );
  }

  ThemeSkinModel copyWith({
    String? key,
    String? name,
    String? icon,
    UnlockType? unlockType,
    bool? isUnlocked,
    SurfaceStyleType? surfaceStyle,
    MascotAssets? mascot,
    TextureAssets? textures,
    SurfaceConfig? surfaceConfig,
  }) {
    return ThemeSkinModel(
      key: key ?? this.key,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      unlockType: unlockType ?? this.unlockType,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      surfaceStyle: surfaceStyle ?? this.surfaceStyle,
      mascot: mascot ?? this.mascot,
      textures: textures ?? this.textures,
      surfaceConfig: surfaceConfig ?? this.surfaceConfig,
    );
  }
}
