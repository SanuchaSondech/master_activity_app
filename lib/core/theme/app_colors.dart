import 'basic/basic_colors.dart';

export 'basic/basic_colors.dart';

/// 🎨 คลาสศูนย์รวมชุดสีของแอปพลิเคชัน (Unified Design Tokens - Colors)
/// ชี้ตรงไปยัง [BasicColors] ผ่าน Type Alias เพื่อให้ทุกหน้าจอในโปรเจกต์
/// สามารถเรียกใช้สีผ่านรูปแบบเดียวกันได้ทั้งสองแบบ:
/// `AppColors.<token>` หรือ `BasicColors.<token>`
typedef AppColors = BasicColors;
