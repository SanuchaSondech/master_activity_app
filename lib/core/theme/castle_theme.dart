import 'base/app_atmosphere_theme.dart';

export 'atmospheres/sage_theme.dart';
export 'atmospheres/sky_blue_theme.dart';
export 'atmospheres/terracotta_theme.dart';
export 'base/app_atmosphere_theme.dart';
export 'basic/basic_colors.dart';

/// 🏰 Castle Atmosphere Theme Facade & Type Alias
/// ชี้ตรงไปยัง [AppAtmosphereTheme] ผ่าน Type Alias เพื่อความเข้ากันได้แบบ 100%
/// สามารถเรียกใช้ได้ทั้ง `CastleAtmosphereTheme.<token>` หรือ `AppAtmosphereTheme.<token>`
typedef CastleAtmosphereTheme = AppAtmosphereTheme;
