import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  final isLoggedIn = false.obs;
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    FirebaseAuth.instance.authStateChanges().listen((user) {
      isLoggedIn.value = user != null;
      if (user != null) {
        // Check if user has profile setup
        _checkUserProfile(user);
      }
    });
  }

  Future<void> _checkUserProfile(User user) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (doc.exists && doc.data()?['displayName'] != null) {
      // User has profile, go to home
      if (Get.currentRoute != '/home') {
        Get.offAllNamed('/home');
      }
    } else {
      // User needs to setup profile
      if (Get.currentRoute != '/profile') {
        Get.offAllNamed('/profile');
      }
    }
  }

  /// Register new user with email and password
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      loading.value = true;

      // Create user with email and password
      final userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;

      // Update display name
      await user.updateDisplayName(displayName);

      // Create user document in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': email,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      loading.value = false;

      // Show success message
      Get.snackbar(
        'ສຳເລັດ',
        'ລົງທະບຽນສຳເລັດແລ້ວ',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      // Navigate to home
      Get.offAllNamed('/home');
    } on FirebaseAuthException catch (e) {
      loading.value = false;
      String message = 'ເກີດຂໍ້ຜິດພາດ';

      switch (e.code) {
        case 'email-already-in-use':
          message = 'ອີເມວນີ້ຖືກໃຊ້ງານແລ້ວ';
          break;
        case 'invalid-email':
          message = 'ອີເມວບໍ່ຖືກຕ້ອງ';
          break;
        case 'operation-not-allowed':
          message = 'ການດຳເນີນງານນີ້ຖືກປິດໃຊ້ງານ';
          break;
        case 'weak-password':
          message = 'ລະຫັດຜ່ານອ່ອນເກີນໄປ';
          break;
        default:
          message = e.message ?? 'ເກີດຂໍ້ຜິດພາດ';
      }

      Get.snackbar(
        'ຜິດພາດ',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      loading.value = false;
      Get.snackbar(
        'ຜິດພາດ',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Login user with email and password
  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      loading.value = true;

      // Sign in with email and password
      final userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;

      // Check if user profile exists
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      loading.value = false;

      if (!doc.exists || doc.data()?['displayName'] == null) {
        // Profile not complete, go to profile page
        Get.offAllNamed('/profile');
      } else {
        // Profile exists, go to home
        Get.offAllNamed('/home');
      }

      Get.snackbar(
        'ສຳເລັດ',
        'ເຂົ້າສູ່ລະບົບສຳເລັດ',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } on FirebaseAuthException catch (e) {
      loading.value = false;
      String message = 'ເກີດຂໍ້ຜິດພາດ';

      switch (e.code) {
        case 'user-not-found':
          message = 'ບໍ່ພົບຜູ້ໃຊ້ນີ້';
          break;
        case 'wrong-password':
          message = 'ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ';
          break;
        case 'invalid-email':
          message = 'ອີເມວບໍ່ຖືກຕ້ອງ';
          break;
        case 'user-disabled':
          message = 'ບັນຊີນີ້ຖືກປິດການໃຊ້ງານ';
          break;
        case 'too-many-requests':
          message = 'ມີການພະຍາຍາມເຂົ້າສູ່ລະບົບຫຼາຍເກີນໄປ ກະລຸນາລອງໃໝ່ພາຍຫຼັງ';
          break;
        case 'invalid-credential':
          message = 'ອີເມວ ຫຼື ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ';
          break;
        default:
          message = e.message ?? 'ເກີດຂໍ້ຜິດພາດ';
      }

      Get.snackbar(
        'ຜິດພາດ',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      loading.value = false;
      Get.snackbar(
        'ຜິດພາດ',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      loading.value = true;
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      loading.value = false;

      Get.snackbar(
        'ສຳເລັດ',
        'ສົ່ງລິ້ງຣີເຊັດລະຫັດຜ່ານໄປຫາອີເມວແລ້ວ',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } on FirebaseAuthException catch (e) {
      loading.value = false;
      String message = 'ເກີດຂໍ້ຜິດພາດ';

      switch (e.code) {
        case 'user-not-found':
          message = 'ບໍ່ພົບອີເມວນີ້ໃນລະບົບ';
          break;
        case 'invalid-email':
          message = 'ອີເມວບໍ່ຖືກຕ້ອງ';
          break;
        default:
          message = e.message ?? 'ເກີດຂໍ້ຜິດພາດ';
      }

      Get.snackbar(
        'ຜິດພາດ',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      loading.value = false;
      Get.snackbar(
        'ຜິດພາດ',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Logout user
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed('/welcome');
  }
}
