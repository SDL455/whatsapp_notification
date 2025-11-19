import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/chat_controller.dart';
import '../../models/message.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/chat/message_bubble.dart';
import '../widgets/chat/chat_input.dart';
import '../widgets/chat/attachment_options_sheet.dart';
import '../widgets/common/custom_dialog.dart';
import '../widgets/common/empty_state.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  String? _partnerName;

  @override
  void initState() {
    super.initState();
    _loadPartnerInfo();

    // Auto-update text state when typing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final toUid = (Get.arguments?['toUid'] ?? '') as String;
      if (toUid.isNotEmpty) {
        try {
          final c = Get.find<ChatController>(tag: toUid);
          _textController.addListener(() {
            c.text.value = _textController.text;
          });
        } catch (e) {
          // Controller not ready yet
        }
      }
    });
  }

  Future<void> _loadPartnerInfo() async {
    final toUid = (Get.arguments?['toUid'] ?? '') as String;
    if (toUid.isEmpty) return;

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(toUid).get();
    if (doc.exists) {
      setState(() {
        _partnerName = doc.data()?['displayName'] ?? 'ຜູ້ໃຊ້';
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toUid = (Get.arguments?['toUid'] ?? '') as String;
    final c = Get.put(ChatController(), tag: toUid);
    c.bindTo(toUid);

    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      appBar: _buildAppBar(context, c),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/chat_bg.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.9),
              BlendMode.lighten,
            ),
            onError: (exception, stackTrace) {
              // If image not found, use solid color
            },
          ),
        ),
        child: Column(
          children: [
            // Messages List
            Expanded(child: _buildMessagesList(c, toUid)),
            // Input Area
            Obx(
              () => ChatInput(
                controller: _textController,
                hasText: c.text.value.trim().isNotEmpty,
                onSend: () {
                  c.text.value = _textController.text;
                  c.sendText();
                  _textController.clear();
                },
                onAttachment: () => _showAttachmentOptions(context, c),
                onMic: () {
                  Get.snackbar('ແຈ້ງເຕືອນ', 'ຟີເຈີບັນທຶກສຽງຈະມາໃນອະນາຄົດ');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, ChatController c) {
    return AppBar(
      backgroundColor: AppColors.primary,
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.backgroundWhite,
            child: Text(
              _partnerName?.isNotEmpty == true
                  ? _partnerName![0].toUpperCase()
                  : 'U',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _partnerName ?? 'ກຳລັງໂຫລດ...',
                  style: AppTextStyles.appBarTitle.copyWith(fontSize: 16),
                ),
                Text(
                  'ອອນໄລນ໌',
                  style: AppTextStyles.appBarSubtitle.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam),
          onPressed: () {
            Get.snackbar('ແຈ້ງເຕືອນ', 'ຟີເຈີວິດີໂອຈະມາໃນອະນາຄົດ');
          },
        ),
        IconButton(
          icon: const Icon(Icons.call),
          onPressed: () {
            Get.snackbar('ແຈ້ງເຕືອນ', 'ຟີເຈີໂທຈະມາໃນອະນາຄົດ');
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'clear') {
              _showClearChatDialog(context, c);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: AppColors.textPrimary),
                  SizedBox(width: 12),
                  Text('ລຶບການສົນທະນາ'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessagesList(ChatController c, String toUid) {
    return Obx(() {
      if (c.messages.isEmpty) {
        return const EmptyState(
          icon: Icons.chat_bubble_outline,
          title: 'ຍັງບໍ່ມີຂໍ້ຄວາມ',
          subtitle: 'ເລີ່ມການສົນທະນາດ້ວຍການສົ່ງຂໍ້ຄວາມ',
        );
      }

      c.markSeen();

      return ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: c.messages.length,
        itemBuilder: (context, i) {
          final m = Message.fromDoc(c.messages[i]);
          final isMe = m.fromUid == c.myUid;
          final isSeen = m.seenBy?.contains(toUid) ?? false;

          return MessageBubble(
            message: m,
            isMe: isMe,
            isSeen: isSeen,
          );
        },
      );
    });
  }

  void _showAttachmentOptions(BuildContext context, ChatController c) {
    AttachmentOptionsSheet.show(
      context: context,
      onImagePick: () => c.sendImage(),
      onCameraPick: () => c.sendCamera(),
      onDocumentPick: () {
        Get.snackbar('ແຈ້ງເຕືອນ', 'ຟີເຈີເອກະສານຈະມາໃນອະນາຄົດ');
      },
    );
  }

  void _showClearChatDialog(BuildContext context, ChatController c) {
    CustomDialog.showConfirmation(
      context: context,
      title: 'ລຶບການສົນທະນາ',
      message: 'ທ່ານແນ່ໃຈບໍ່ວ່າຕ້ອງການລຶບການສົນທະນານີ້?',
      confirmText: 'ລຶບ',
      cancelText: 'ຍົກເລີກ',
      confirmColor: AppColors.error,
    ).then((result) {
      if (result == true) {
        // Implement clear chat functionality
        Get.snackbar('ແຈ້ງເຕືອນ', 'ຟີເຈີລຶບການສົນທະນາຈະມາໃນອະນາຄົດ');
      }
    });
  }
}
