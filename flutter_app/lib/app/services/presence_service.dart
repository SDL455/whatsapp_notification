import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  PresenceService._();
  static final PresenceService instance = PresenceService._();

  final db = FirebaseDatabase.instance;

  Future<void> connect() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final statusRef = db.ref('status/$uid');
    final connectedRef = db.ref('.info/connected');
    connectedRef.onValue.listen((event) {
      final connected = event.snapshot.value == true;
      if (connected) {
        final onDisconnect = statusRef.onDisconnect();
        onDisconnect.set({'state': 'offline', 'last_changed': ServerValue.timestamp});
        statusRef.set({'state': 'online', 'last_changed': ServerValue.timestamp});
      }
    });
  }
}