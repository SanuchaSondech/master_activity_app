import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:master_activity_app/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:master_activity_app/core/errors/errors.dart';
import '../../../../core/utils/app_assets.dart';
import '../providers/user_profile_provider.dart';

/// 🖼️ BottomSheet สำหรับเลือกรูปโปรไฟล์ (Gallery หรือรูปมาสคอต)
class AvatarSelectionSheet extends ConsumerStatefulWidget {
  const AvatarSelectionSheet({super.key});

  static Future<void> show(BuildContext context) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AvatarSelectionSheet(),
    );
  }

  @override
  ConsumerState<AvatarSelectionSheet> createState() => _AvatarSelectionSheetState();
}

class _AvatarSelectionSheetState extends ConsumerState<AvatarSelectionSheet> {
  bool _isLoading = false;

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() => _isLoading = true);

      final user = ref.read(currentUserProvider);
      final userId = user?.id ?? 'guest_user';

      String savedPath = pickedFile.path;

      // บันทึกลงเครื่องแบบ Local File Storage ป้องกันไฟล์ชั่วคราวถูกล้าง
      if (!kIsWeb) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedFile = await File(pickedFile.path).copy('${appDir.path}/$fileName');
        savedPath = savedFile.path;
      }

      // อัปเดต Profile ทันที (0ms UI Feedback)
      await ref.read(userProfileProvider.notifier).updateProfile(
            avatarUrl: savedPath,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'เปลี่ยนรูปโปรไฟล์เรียบร้อยแล้ว!',
              style: GoogleFonts.prompt(fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF81B29A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }

      // ซิงก์ขึ้น Supabase Storage เบื้องหลัง (หากออนไลน์และล็อกอินอยู่)
      _syncToSupabase(savedPath, userId);
    } catch (e) {
      if (mounted) {
        final failure = AppErrorHandler.handle(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              failure.message,
              style: GoogleFonts.prompt(),
            ),
            backgroundColor: const Color(0xFFD64545),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _syncToSupabase(String filePath, String userId) async {
    try {
      final supabase = Supabase.instance.client;
      if (supabase.auth.currentSession == null || userId == 'guest_user') return;

      final file = File(filePath);
      if (!await file.exists()) return;

      final bytes = await file.readAsBytes();
      final remoteFileName = 'avatar_$userId.jpg';
      final remotePath = '$userId/$remoteFileName';

      await supabase.storage.from('avatars').uploadBinary(
            remotePath,
            bytes,
            fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
          );

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(remotePath);
      // เพิ่ม timestamp ป้องกัน image cache ค้าง
      final versionedUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      await ref.read(userProfileProvider.notifier).updateProfile(
            avatarUrl: versionedUrl,
          );
      debugPrint('✅ Synced avatar to Supabase: $versionedUrl');
    } catch (e) {
      debugPrint('⚠️ Supabase avatar sync notice: $e (local avatar remains active)');
    }
  }

  Future<void> _selectAssetAvatar(String assetPath) async {
    HapticFeedback.selectionClick();
    await ref.read(userProfileProvider.notifier).updateProfile(
          avatarUrl: assetPath,
        );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'เปลี่ยนรูปมาสคอตเรียบร้อยแล้ว!',
            style: GoogleFonts.prompt(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF81B29A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF9),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: Color(0xFF2B1D16), width: 3.0),
          left: BorderSide(color: Color(0xFF2B1D16), width: 3.0),
          right: BorderSide(color: Color(0xFF2B1D16), width: 3.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            offset: Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ขีดดึงขอบบน
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6C8B8),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // หัวเรื่อง
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE8D5),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF2B1D16), width: 1.5),
                  ),
                  child: const Icon(
                    Icons.add_a_photo_rounded,
                    size: 20,
                    color: Color(0xFFD96B43),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'เลือกรูปโปรไฟล์',
                  style: GoogleFonts.prompt(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2B1D16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // ปุ่มหลัก: เลือกจากแกลเลอรี
            GestureDetector(
              onTap: _isLoading ? null : _pickFromGallery,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE07A5F), Color(0xFFC85A3F)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2B1D16), width: 2.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF2B1D16),
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    else ...[
                      const Icon(Icons.photo_library_rounded, color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'เลือกจากแกลเลอรี (Gallery)',
                        style: GoogleFonts.prompt(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // แถวตัวเลือกรูปมาสคอตเริ่มต้น
            Text(
              'หรือเลือกใช้รูปมาสคอตน่ารัก',
              style: GoogleFonts.prompt(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7A5B45),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                // มาสคอตแมวส้ม
                Expanded(
                  child: _MascotOptionCard(
                    title: 'น้องแมวส้ม',
                    assetPath: ProfileAssets.avatarCatConst,
                    onTap: () => _selectAssetAvatar(ProfileAssets.avatarCatConst),
                  ),
                ),
                const SizedBox(width: 12),
                // รูปโปรไฟล์ตั้งต้น
                Expanded(
                  child: _MascotOptionCard(
                    title: 'เริ่มต้น',
                    assetPath: ProfileAssets.avatarDefaultConst,
                    onTap: () => _selectAssetAvatar(ProfileAssets.avatarDefaultConst),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _MascotOptionCard extends StatelessWidget {
  final String title;
  final String assetPath;
  final VoidCallback onTap;

  const _MascotOptionCard({
    required this.title,
    required this.assetPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F3EB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2B1D16), width: 2.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF2B1D16),
              offset: Offset(0, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: SvgPicture.asset(assetPath, fit: BoxFit.contain),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.prompt(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2B1D16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
