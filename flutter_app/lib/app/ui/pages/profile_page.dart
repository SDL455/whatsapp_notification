import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/common/custom_button.dart';
import '../widgets/common/custom_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _nameController.text = data['displayName'] ?? '';
        _bioController.text = data['bio'] ?? '';
        _isEditing = data['displayName'] != null;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final canGoBack = Get.previousRoute != '';

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          _isEditing ? 'ແກ້ໄຂໂປຣໄຟລ໌' : 'ຕັ້ງຄ່າໂປຣໄຟລ໌',
          style: AppTextStyles.appBarTitle,
        ),
        leading: canGoBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Get.back(),
              )
            : null,
        automaticallyImplyLeading: canGoBack,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Profile Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        _nameController.text.isNotEmpty
                            ? _nameController.text[0].toUpperCase()
                            : user?.email?[0].toUpperCase() ?? 'U',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.backgroundWhite,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: AppColors.textOnPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Email Display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.email_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ອີເມວ',
                              style: AppTextStyles.captionSmall.copyWith(
                                color: AppColors.textHint,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.email ?? 'ບໍ່ມີອີເມວ',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Name Field
                CustomTextField(
                  controller: _nameController,
                  labelText: 'ຊື່ເຕັມ',
                  hintText: 'ປ້ອນຊື່ຂອງທ່ານ',
                  prefixIcon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'ກະລຸນາປ້ອນຊື່ຂອງທ່ານ';
                    }
                    if (value.trim().length < 2) {
                      return 'ຊື່ຕ້ອງມີຢ່າງໜ້ອຍ 2 ຕົວອັກສອນ';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {}); // Update avatar letter
                  },
                ),
                const SizedBox(height: 20),

                // Bio Field
                CustomTextField(
                  controller: _bioController,
                  labelText: 'ຂໍ້ຄວາມແນະນຳຕົວ',
                  hintText: 'ບອກບາງສິ່ງບາງຢ່າງກ່ຽວກັບຕົວທ່ານ...',
                  prefixIcon: Icons.info_outline,
                  maxLines: 3,
                  maxLength: 150,
                ),
                const SizedBox(height: 32),

                // Save Button
                CustomButton(
                  text:
                      _isEditing ? 'ບັນທຶກການປ່ຽນແປງ' : 'ບັນທຶກ & ເຂົ້າສູ່ແອັບ',
                  isLoading: _isLoading,
                  onPressed: _saveProfile,
                ),

                if (_isEditing) ...[
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'ຍົກເລີກ',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final user = FirebaseAuth.instance.currentUser!;

      // Update display name
      await user.updateDisplayName(_nameController.text.trim());

      // Update Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'displayName': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
        'email': user.email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      Get.snackbar(
        'ສຳເລັດ',
        'ບັນທຶກໂປຣໄຟລ໌ສຳເລັດແລ້ວ',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      // Navigate to home if first time setup
      if (!_isEditing) {
        Get.offAllNamed('/home');
      } else {
        Get.back();
      }
    } catch (e) {
      Get.snackbar(
        'ຜິດພາດ',
        'ບໍ່ສາມາດບັນທຶກໂປຣໄຟລ໌ໄດ້: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
