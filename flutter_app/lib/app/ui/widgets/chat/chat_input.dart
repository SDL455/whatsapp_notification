import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Widget ສຳລັບປ້ອນຂໍ້ຄວາມໃນ Chat
class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAttachment;
  final VoidCallback onMic;
  final String hintText;
  final bool hasText;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onAttachment,
    required this.onMic,
    this.hintText = 'ຂໍ້ຄວາມ',
    required this.hasText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Attach Button
            IconButton(
              icon: const Icon(
                Icons.add,
                color: AppColors.primary,
              ),
              onPressed: onAttachment,
            ),
            // Text Input
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: hintText,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Send Button
            CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 24,
              child: IconButton(
                icon: Icon(
                  hasText ? Icons.send : Icons.mic,
                  color: AppColors.textOnPrimary,
                  size: 22,
                ),
                onPressed: hasText ? onSend : onMic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

