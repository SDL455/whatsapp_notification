import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/common/custom_button.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 40),
              // Logo and Title Section
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // WhatsApp-like logo circle
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundWhite,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.overlay,
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chat_bubble_rounded,
                        size: 60,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'ຍິນດີຕ້ອນຮັບ',
                      style: AppTextStyles.heading1.copyWith(
                        color: AppColors.textOnPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'WhatsApp GetX',
                      style: AppTextStyles.heading2.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'ສື່ສານງ່າຍ ສະດວກ ປອດໄພ\nກັບແອັບພລິເຄຊັນແຊັດທີ່ທັນສະໄໝ',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white60,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Buttons Section
              Column(
                children: [
                  // Register Button
                  CustomButton(
                    text: 'ລົງທະບຽນ',
                    backgroundColor: AppColors.backgroundWhite,
                    textColor: AppColors.primary,
                    onPressed: () => Get.toNamed('/register'),
                  ),
                  const SizedBox(height: 16),
                  // Login Button
                  CustomButton(
                    text: 'ເຂົ້າສູ່ລະບົບ',
                    isOutlined: true,
                    textColor: AppColors.textOnPrimary,
                    onPressed: () => Get.toNamed('/login'),
                  ),
                  const SizedBox(height: 24),
                  // Terms and Privacy
                  Text(
                    'ການສະໝັກໃຊ້ຫມາຍເຖິງການຍອມຮັບ\nເງື່ອນໄຂການໃຊ້ງານ ແລະ ນະໂຍບາຍຄວາມເປັນສ່ວນຕົວ',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.captionSmall.copyWith(
                      color: Colors.white54,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
