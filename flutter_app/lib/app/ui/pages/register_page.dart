import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/common/custom_button.dart';
import '../widgets/common/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text('ລົງທະບຽນ', style: AppTextStyles.heading1),
                const SizedBox(height: 8),
                Text(
                  'ສ້າງບັນຊີໃໝ່ເພື່ອເລີ່ມໃຊ້ງານ',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),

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
                ),
                const SizedBox(height: 20),

                // Email Field
                CustomTextField(
                  controller: _emailController,
                  labelText: 'ອີເມວ',
                  hintText: 'example@email.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'ກະລຸນາປ້ອນອີເມວ';
                    }
                    if (!GetUtils.isEmail(value.trim())) {
                      return 'ກະລຸນາປ້ອນອີເມວທີ່ຖືກຕ້ອງ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password Field
                CustomTextField(
                  controller: _passwordController,
                  labelText: 'ລະຫັດຜ່ານ',
                  hintText: 'ປ້ອນລະຫັດຜ່ານ',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ກະລຸນາປ້ອນລະຫັດຜ່ານ';
                    }
                    if (value.length < 6) {
                      return 'ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Confirm Password Field
                CustomTextField(
                  controller: _confirmPasswordController,
                  labelText: 'ຢືນຢັນລະຫັດຜ່ານ',
                  hintText: 'ປ້ອນລະຫັດຜ່ານອີກຄັ້ງ',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ກະລຸນາຢືນຢັນລະຫັດຜ່ານ';
                    }
                    if (value != _passwordController.text) {
                      return 'ລະຫັດຜ່ານບໍ່ກົງກັນ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // Register Button
                Obx(() => CustomButton(
                      text: 'ລົງທະບຽນ',
                      isLoading: authController.loading.value,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          await authController.register(
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                            displayName: _nameController.text.trim(),
                          );
                        }
                      },
                    )),
                const SizedBox(height: 24),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ມີບັນຊີແລ້ວບໍ? ',
                      style: AppTextStyles.bodySmall,
                    ),
                    TextButton(
                      onPressed: () => Get.offNamed('/login'),
                      child: Text(
                        'ເຂົ້າສູ່ລະບົບ',
                        style: AppTextStyles.buttonSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
