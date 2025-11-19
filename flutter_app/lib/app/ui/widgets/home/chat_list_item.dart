import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget ສຳລັບສະແດງລາຍການ Chat ໃນໜ້າຫຼັກ
class ChatListItem extends StatelessWidget {
  final String displayName;
  final String lastMessage;
  final String timeAgo;
  final int unreadCount;
  final VoidCallback onTap;

  const ChatListItem({
    super.key,
    required this.displayName,
    required this.lastMessage,
    required this.timeAgo,
    required this.unreadCount,
    required this.onTap,
  });

  /// Factory constructor ເພື່ອສ້າງຈາກ Firestore data
  factory ChatListItem.fromFirestore({
    required String displayName,
    required Map<String, dynamic> chatData,
    required VoidCallback onTap,
  }) {
    final lastMessage = chatData['lastMessage'] ?? '';
    final lastMessageTime = chatData['lastMessageTime'] as Timestamp?;
    final unreadCount = chatData['unreadCount'] ?? 0;

    String timeAgo = '';
    if (lastMessageTime != null) {
      final now = DateTime.now();
      final messageTime = lastMessageTime.toDate();
      final difference = now.difference(messageTime);

      if (difference.inDays > 0) {
        timeAgo = '${difference.inDays} ມື້ກ່ອນ';
      } else if (difference.inHours > 0) {
        timeAgo = '${difference.inHours} ຊົ່ວໂມງກ່ອນ';
      } else if (difference.inMinutes > 0) {
        timeAgo = '${difference.inMinutes} ນາທີກ່ອນ';
      } else {
        timeAgo = 'ຫາກໍ່';
      }
    }

    return ChatListItem(
      displayName: displayName,
      lastMessage: lastMessage.isEmpty ? 'ເລີ່ມການສົນທະນາ' : lastMessage,
      timeAgo: timeAgo,
      unreadCount: unreadCount,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.primary,
        child: Text(
          displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
          style: const TextStyle(
            color: AppColors.textOnPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(displayName, style: AppTextStyles.chatTitle),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.chatSubtitle,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            timeAgo,
            style: AppTextStyles.captionSmall.copyWith(
              color: unreadCount > 0 ? AppColors.secondary : AppColors.textHint,
              fontWeight:
                  unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (unreadCount > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: const TextStyle(
                  color: AppColors.textOnPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}

