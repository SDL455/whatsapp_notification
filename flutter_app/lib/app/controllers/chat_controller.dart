import 'dart:io';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';

class ChatController extends GetxController {
  final messages = <QueryDocumentSnapshot>[].obs;
  final text = ''.obs;
  final isSending = false.obs;
  late String toUid;
  String get myUid => FirebaseAuth.instance.currentUser!.uid;

  String chatIdFor(String a, String b) {
    final list = [a, b]..sort();
    return '${list[0]}_${list[1]}';
  }

  void bindTo(String partner) {
    toUid = partner;
    final chatId = chatIdFor(myUid, toUid);
    FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .listen((qs) {
      messages.assignAll(qs.docs);
    });
  }

  Future<void> sendText() async {
    if (text.value.trim().isEmpty) return;
    final chatId = chatIdFor(myUid, toUid);
    final chatRef = FirebaseFirestore.instance.collection('chats').doc(chatId);
    final messageText = text.value.trim();
    final timestamp = FieldValue.serverTimestamp();

    await chatRef.set({
      'members': [myUid, toUid],
      'createdAt': timestamp
    }, SetOptions(merge: true));
    await chatRef.collection('messages').add({
      'fromUid': myUid,
      'toUid': toUid,
      'text': messageText,
      'createdAt': timestamp,
      'chatId': chatId,
      'seenBy': [myUid],
    });

    // Update chat history for both users
    await _updateChatHistory(myUid, toUid, messageText, timestamp);
    await _updateChatHistory(toUid, myUid, messageText, timestamp);

    text.value = '';
  }

  Future<void> sendImage() async {
    try {
      final picker = ImagePicker();
      final x =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (x == null) {
        Get.snackbar('ແຈ້ງເຕືອນ', 'ຍົກເລີກການເລືອກຮູບພາບ');
        return;
      }

      isSending.value = true;
      Get.snackbar('ກຳລັງສົ່ງ', 'ກຳລັງອັບໂຫຼດຮູບພາບ...',
          showProgressIndicator: true, duration: const Duration(seconds: 30));

      final url = await StorageService.instance.uploadImage(File(x.path));
      final chatId = chatIdFor(myUid, toUid);
      final chatRef =
          FirebaseFirestore.instance.collection('chats').doc(chatId);
      final timestamp = FieldValue.serverTimestamp();

      await chatRef.set({
        'members': [myUid, toUid],
        'createdAt': timestamp
      }, SetOptions(merge: true));
      await chatRef.collection('messages').add({
        'fromUid': myUid,
        'toUid': toUid,
        'text': '',
        'mediaUrl': url,
        'createdAt': timestamp,
        'chatId': chatId,
        'seenBy': [myUid],
      });

      // Update chat history for both users
      await _updateChatHistory(myUid, toUid, '📷 ຮູບພາບ', timestamp);
      await _updateChatHistory(toUid, myUid, '📷 ຮູບພາບ', timestamp);

      Get.closeAllSnackbars();
      Get.snackbar('ສຳເລັດ', 'ສົ່ງຮູບພາບສຳເລັດແລ້ວ',
          duration: const Duration(seconds: 2));
    } catch (e) {
      Get.closeAllSnackbars();
      Get.snackbar('ຜິດພາດ', 'ບໍ່ສາມາດສົ່ງຮູບພາບໄດ້: $e',
          duration: const Duration(seconds: 3));
      print('Error sending image: $e');
    } finally {
      isSending.value = false;
    }
  }

  Future<void> sendCamera() async {
    try {
      final picker = ImagePicker();
      final x =
          await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (x == null) {
        Get.snackbar('ແຈ້ງເຕືອນ', 'ຍົກເລີກການຖ່າຍຮູບ');
        return;
      }

      isSending.value = true;
      Get.snackbar('ກຳລັງສົ່ງ', 'ກຳລັງອັບໂຫຼດຮູບພາບ...',
          showProgressIndicator: true, duration: const Duration(seconds: 30));

      final url = await StorageService.instance.uploadImage(File(x.path));
      final chatId = chatIdFor(myUid, toUid);
      final chatRef =
          FirebaseFirestore.instance.collection('chats').doc(chatId);
      final timestamp = FieldValue.serverTimestamp();

      await chatRef.set({
        'members': [myUid, toUid],
        'createdAt': timestamp
      }, SetOptions(merge: true));
      await chatRef.collection('messages').add({
        'fromUid': myUid,
        'toUid': toUid,
        'text': '',
        'mediaUrl': url,
        'createdAt': timestamp,
        'chatId': chatId,
        'seenBy': [myUid],
      });

      // Update chat history for both users
      await _updateChatHistory(myUid, toUid, '📷 ຮູບພາບ', timestamp);
      await _updateChatHistory(toUid, myUid, '📷 ຮູບພາບ', timestamp);

      Get.closeAllSnackbars();
      Get.snackbar('ສຳເລັດ', 'ສົ່ງຮູບພາບສຳເລັດແລ້ວ',
          duration: const Duration(seconds: 2));
    } catch (e) {
      Get.closeAllSnackbars();
      Get.snackbar('ຜິດພາດ', 'ບໍ່ສາມາດສົ່ງຮູບພາບໄດ້: $e',
          duration: const Duration(seconds: 3));
      print('Error sending camera image: $e');
    } finally {
      isSending.value = false;
    }
  }

  Future<void> markSeen() async {
    final updates = messages.where((d) {
      final m = d.data() as Map<String, dynamic>;
      final seen =
          List<String>.from((m['seenBy'] ?? []).map((e) => e.toString()));
      return !seen.contains(myUid);
    }).toList();
    final batch = FirebaseFirestore.instance.batch();
    for (final d in updates) {
      final m = d.data() as Map<String, dynamic>;
      final seen =
          List<String>.from((m['seenBy'] ?? []).map((e) => e.toString()));
      batch.update(d.reference, {
        'seenBy': [...seen, myUid]
      });
    }
    if (updates.isNotEmpty) await batch.commit();
  }

  // Helper function to update chat history in users/{uid}/chats/{partnerId}
  Future<void> _updateChatHistory(
    String userUid,
    String partnerUid,
    String lastMessage,
    FieldValue timestamp,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userUid)
          .collection('chats')
          .doc(partnerUid)
          .set({
        'lastMessage': lastMessage,
        'lastMessageTime': timestamp,
        'partnerId': partnerUid,
      }, SetOptions(merge: true));
    } catch (e) {
      // Silently fail if user document doesn't exist yet
      print('Error updating chat history: $e');
    }
  }
}
