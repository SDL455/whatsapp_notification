import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../widgets/home/chat_list_item.dart';
// import '../widgets/home/empty_chat_state.dart';
import '../widgets/common/custom_dialog.dart';
import '../widgets/common/empty_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'WhatsApp',
          style: AppTextStyles.appBarTitle.copyWith(letterSpacing: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context, uid),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'profile') {
                Get.toNamed('/profile');
              } else if (value == 'logout') {
                _showLogoutDialog(context, auth);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: AppColors.textPrimary),
                    SizedBox(width: 12),
                    Text('ໂປຣໄຟລ໌'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.textPrimary),
                    SizedBox(width: 12),
                    Text('ອອກຈາກລະບົບ'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          labelColor: AppColors.backgroundGrey,
          unselectedLabelColor: AppColors.textSecondary,
          controller: _tabController,
          indicatorColor: AppColors.textPrimary,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'ກຸ່ມ'),
            Tab(icon: Icon(Icons.chat), text: 'ແຊັດ'),
            Tab(icon: Icon(Icons.call), text: 'ໂທ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Groups Tab
          const EmptyState(
            icon: Icons.people_outline,
            title: 'ຟີເຈີກຸ່ມຈະມາໃນອະນາຄົດ',
          ),
          // Chats Tab
          _buildChatsTab(uid),
          // Calls Tab
          const EmptyState(
            icon: Icons.call_outlined,
            title: 'ຟີເຈີໂທຈະມາໃນອະນາຄົດ',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSearchDialog(context, uid),
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.chat, color: AppColors.textOnPrimary),
      ),
    );
  }

  Widget _buildChatsTab(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('chats')
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'ຍັງບໍ່ມີຂໍ້ຄວາມ',
            subtitle: 'ເລີ່ມການສົນທະນາດ້ວຍການສົ່ງຂໍ້ຄວາມ',
          );
        }

        return ListView.separated(
          itemCount: snapshot.data!.docs.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final chatDoc = snapshot.data!.docs[index];
            final chatData = chatDoc.data() as Map<String, dynamic>;
            final partnerId = chatDoc.id;

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(partnerId)
                  .get(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: const Icon(Icons.person,
                          color: AppColors.textOnPrimary),
                    ),
                    title: Text('ກຳລັງໂຫລດ...', style: AppTextStyles.chatTitle),
                  );
                }

                final userData =
                    userSnapshot.data!.data() as Map<String, dynamic>?;
                final displayName = userData?['displayName'] ?? 'ຜູ້ໃຊ້';

                return ChatListItem.fromFirestore(
                  displayName: displayName,
                  chatData: chatData,
                  onTap: () =>
                      Get.toNamed('/chat', arguments: {'toUid': partnerId}),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showSearchDialog(BuildContext context, String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ເລືອກຜູ້ໃຊ້ເພື່ອເລີ່ມແຊັດ'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where(FieldPath.documentId, isNotEqualTo: uid)
                .orderBy(FieldPath.documentId)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text('ບໍ່ມີຜູ້ໃຊ້ອື່ນໃນລະບົບ'),
                );
              }

              final users = snapshot.data!.docs;

              return ListView.separated(
                itemCount: users.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final userDoc = users[index];
                  final userData = userDoc.data() as Map<String, dynamic>;
                  final displayName = userData['displayName'] ?? 'ຜູ້ໃຊ້';
                  final email = userData['email'] ?? '';
                  final photoUrl = userData['photoUrl'];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary,
                      backgroundImage:
                          photoUrl != null ? NetworkImage(photoUrl) : null,
                      child: photoUrl == null
                          ? Text(
                              displayName.isNotEmpty
                                  ? displayName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.textOnPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    title: Text(
                      displayName,
                      style: AppTextStyles.chatTitle,
                    ),
                    subtitle: Text(
                      email,
                      style: AppTextStyles.chatSubtitle,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed('/chat', arguments: {'toUid': userDoc.id});
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ຍົກເລີກ'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthController auth) {
    CustomDialog.showConfirmation(
      context: context,
      title: 'ອອກຈາກລະບົບ',
      message: 'ທ່ານແນ່ໃຈບໍ່ວ່າຕ້ອງການອອກຈາກລະບົບ?',
      confirmText: 'ອອກຈາກລະບົບ',
      cancelText: 'ຍົກເລີກ',
      confirmColor: AppColors.error,
    ).then((result) {
      if (result == true) {
        auth.logout();
      }
    });
  }
}
