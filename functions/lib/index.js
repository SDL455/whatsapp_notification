"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onDirectMessage = void 0;
const admin = require("firebase-admin");
const functions = require("firebase-functions/v1");
admin.initializeApp();
const db = admin.firestore();
function buildChatId(a, b) { return [a, b].sort().join("_"); }
async function sendToUser(uid, notif) {
    const tokensSnap = await db.collection("users").doc(uid).collection("fcmTokens").get();
    const tokens = tokensSnap.docs.map(d => d.id).filter(Boolean);
    if (!tokens.length)
        return;
    notif.tokens = tokens;
    const resp = await admin.messaging().sendEachForMulticast(notif);
    const invalid = [];
    resp.responses.forEach((r, i) => {
        if (!r.success && r.error && (r.error.code === "messaging/registration-token-not-registered" ||
            r.error.code === "messaging/invalid-registration-token"))
            invalid.push(tokens[i]);
    });
    if (invalid.length) {
        const batch = db.batch();
        invalid.forEach(t => batch.delete(db.collection("users").doc(uid).collection("fcmTokens").doc(t)));
        await batch.commit();
    }
}
exports.onDirectMessage = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onCreate(async (snap, ctx) => {
    const data = snap.data();
    const { text, fromUid, toUid, mediaUrl } = data;
    // Get sender's name
    let senderName = "ຜູ້ໃຊ້";
    try {
        const userDoc = await db.collection("users").doc(fromUid).get();
        if (userDoc.exists) {
            const userData = userDoc.data();
            senderName = userData?.displayName || userData?.phoneNumber || senderName;
        }
    }
    catch (e) {
        console.error("Error fetching sender name:", e);
    }
    const body = mediaUrl ? "ສົ່ງຮູບພາບມາໃຫ້ທ່ານ" : (text?.slice(0, 120) || "ມີຂໍ້ຄວາມໃຫມ່");
    const title = senderName;
    await sendToUser(toUid, {
        tokens: [],
        // Remove notification field to ensure data-only message for background handler
        data: {
            fromUid,
            toUid,
            chatId: ctx.params.chatId,
            messageId: ctx.params.messageId,
            title,
            body,
            senderName,
            text: text || "",
            mediaUrl: mediaUrl || ""
        },
        android: { priority: "high" },
        apns: {
            payload: {
                aps: {
                    contentAvailable: true,
                    sound: "default",
                    alert: {
                        title,
                        body
                    }
                }
            }
        }
    });
});
//# sourceMappingURL=index.js.map