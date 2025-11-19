import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/common/custom_button.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/common/custom_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
                Text('ເຂົ້າສູ່ລະບົບ', style: AppTextStyles.heading1),
                const SizedBox(height: 8),
                Text(
                  'ຍິນດີຕ້ອນຮັບກັບຄືນ! ກະລຸນາເຂົ້າສູ່ລະບົບ',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 50),

                // Illustration or Icon
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chat_bubble_rounded,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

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
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      _showForgotPasswordDialog(context, authController);
                    },
                    child: Text(
                      'ລືມລະຫັດຜ່ານ?',
                      style: AppTextStyles.buttonSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Login Button
                Obx(() => CustomButton(
                      text: 'ເຂົ້າສູ່ລະບົບ',
                      isLoading: authController.loading.value,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          await authController.login(
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                          );
                        }
                      },
                    )),
                const SizedBox(height: 24),

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ຍັງບໍ່ມີບັນຊີບໍ? ',
                      style: AppTextStyles.bodySmall,
                    ),
                    TextButton(
                      onPressed: () => Get.offNamed('/register'),
                      child: Text(
                        'ລົງທະບຽນ',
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

  void _showForgotPasswordDialog(
      BuildContext context, AuthController authController) {
    CustomDialog.showInput(
      context: context,
      title: 'ລືມລະຫັດຜ່ານ',
      hintText: 'ປ້ອນອີເມວຂອງທ່ານ',
      labelText: 'ອີເມວ',
      prefixIcon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
      confirmText: 'ສົ່ງ',
      cancelText: 'ຍົກເລີກ',
    ).then((email) async {
      if (email == null || email.isEmpty) return;
      await authController.resetPassword(email);
    });
  }
}
