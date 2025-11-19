# ⚠️ ຕ້ອງ Deploy Cloud Functions!

## ການປ່ຽນແປງທີ່ເຮັດ

ໄດ້ແກ້ໄຂ `src/index.ts` ເພື່ອແກ້ບັນຫາ background notifications:
- ✅ ແກ້ iOS payload ໃຫ້ໃຊ້ `"content-available": 1`
- ✅ ເພີ່ມ apns headers
- ✅ ເພີ່ມ `type: "chat_message"` ໃນ data

## ຄຳສັ່ງ Deploy

```bash
cd functions
firebase deploy --only functions
```

ຫຼື deploy ສະເພາະ function:
```bash
firebase deploy --only functions:onDirectMessage
```

## ກວດເບິ່ງວ່າ Deploy ສຳເລັດ

```bash
firebase functions:log
```

## ຫຼັງ Deploy

1. Rebuild Flutter app ທັງ iOS ແລະ Android
2. ທົດສອບ background notifications
3. ກວດເບິ່ງ logs

---

**ຫມາຍເຫດ:** Cloud Functions ຕ້ອງ deploy ກ່ອນຈຶ່ງຈະເຮັດວຽກ!

