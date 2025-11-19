import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Bottom sheet ສຳລັບເລືອກປະເພດໄຟລ໌ແນບ
class AttachmentOptionsSheet extends StatelessWidget {
  final VoidCallback onImagePick;
  final VoidCallback onCameraPick;
  final VoidCallback onDocumentPick;

  const AttachmentOptionsSheet({
    super.key,
    required this.onImagePick,
    required this.onCameraPick,
    required this.onDocumentPick,
  });

  static Future<void> show({
    required BuildContext context,
    required VoidCallback onImagePick,
    required VoidCallback onCameraPick,
    required VoidCallback onDocumentPick,
  }) {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AttachmentOptionsSheet(
        onImagePick: onImagePick,
        onCameraPick: onCameraPick,
        onDocumentPick: onDocumentPick,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AttachmentOption(
            icon: Icons.image,
            label: 'ຮູບພາບ',
            onTap: () {
              Navigator.pop(context);
              onImagePick();
            },
          ),
          _AttachmentOption(
            icon: Icons.camera_alt,
            label: 'ກ້ອງຖ່າຍຮູບ',
            onTap: () {
              Navigator.pop(context);
              onCameraPick();
            },
          ),
          _AttachmentOption(
            icon: Icons.insert_drive_file,
            label: 'ເອກະສານ',
            onTap: () {
              Navigator.pop(context);
              onDocumentPick();
            },
          ),
        ],
      ),
    );
  }
}

class _AttachmentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary,
        child: Icon(icon, color: AppColors.textOnPrimary),
      ),
      title: Text(label, style: AppTextStyles.bodyMedium),
      onTap: onTap,
    );
  }
}
