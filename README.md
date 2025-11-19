
# WhatsApp-like Chat (Flutter + Firebase + GetX)

- จัดการสถานะ/นำทางด้วย **GetX**
- Login/สมัครด้วย **Phone Auth (OTP)**
- ตั้งโปรไฟล์ครั้งแรก
- ค้นหาเพื่อนด้วยเบอร์โทร + แชต 1-1 (Firestore) พร้อม read receipts
- ส่งรูป (Firebase Storage)
- Presence (Realtime Database)
- Cloud Functions → FCM + awesome_notifications (foreground)

## เริ่มต้น
1) Firebase: เปิด Authentication(Phone), Firestore, Realtime DB, Storage, Cloud Messaging
2) ใส่คอนฟิก:
   - Android: `flutter_app/android/app/google-services.json`
   - iOS: `flutter_app/ios/Runner/GoogleService-Info.plist`
3) รันแอป:
```bash
cd flutter_app
flutter pub get
flutter run
```
4) ดีพลอยฟังก์ชัน:
```bash
cd ../functions
npm i
firebase deploy --only functions
```
