import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  Future<String> uploadImage(File file) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final path = 'chat_media/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = FirebaseStorage.instance.ref(path);
    await ref.putFile(file);

    return await ref.getDownloadURL();
  }
}
