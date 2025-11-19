import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String fromUid;
  final String toUid;
  final String text;
  final String? mediaUrl;
  final DateTime? createdAt;
  final String chatId;
  final List<dynamic>? seenBy;

  Message({required this.id, required this.fromUid, required this.toUid, required this.text, required this.mediaUrl, required this.createdAt, required this.chatId, required this.seenBy});

  factory Message.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      fromUid: (d['fromUid'] ?? '') as String,
      toUid: (d['toUid'] ?? '') as String,
      text: (d['text'] ?? '') as String,
      mediaUrl: d['mediaUrl'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      chatId: (d['chatId'] ?? '') as String,
      seenBy: d['seenBy'] as List<dynamic>?,
    );
  }
}