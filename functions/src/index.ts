import * as admin from "firebase-admin";
import * as functions from "firebase-functions/v1";
admin.initializeApp();
const db = admin.firestore();

function buildChatId(a: string, b: string) { return [a, b].sort().join("_"); }

async function sendToUser(uid: string, notif: admin.messaging.MulticastMessage) {
  const tokensSnap = await db.collection("users").doc(uid).collection("fcmTokens").get();
  const tokens = tokensSnap.docs.map(d => d.id).filter(Boolean);
  if (!tokens.length) return;
  notif.tokens = tokens;
  const resp = await admin.messaging().sendEachForMulticast(notif);
  const invalid: string[] = [];
  resp.responses.forEach((r,i)=>{
    if (!r.success && r.error && (
      r.error.code === "messaging/registration-token-not-registered" ||
      r.error.code === "messaging/invalid-registration-token")) invalid.push(tokens[i]);
  });
  if (invalid.length) {
    const batch = db.batch();
    invalid.forEach(t => batch.delete(db.collection("users").doc(uid).collection("fcmTokens").doc(t)));
    await batch.commit();
  }
}

export const onDirectMessage = functions.firestore
  .document("chats/{chatId}/messages/{messageId}")
  .onCreate(async (snap, ctx) => {
    const data = snap.data() as any;
    const { text, fromUid, toUid, mediaUrl } = data;
    
    // Get sender's name
    let senderName = "ຜູ້ໃຊ້";
    try {
      const userDoc = await db.collection("users").doc(fromUid).get();
      if (userDoc.exists) {
        const userData = userDoc.data();
        senderName = userData?.displayName || userData?.phoneNumber || senderName;
      }
    } catch (e) {
      console.error("Error fetching sender name:", e);
    }
    
    const body = mediaUrl ? "ສົ່ງຮູບພາບມາໃຫ້ທ່ານ" : (text?.slice(0,120) || "ມີຂໍ້ຄວາມໃຫມ່");
    const title = senderName;
    
    await sendToUser(toUid, {
      tokens: [],
      // Data-only message for background handler
      data: {
        fromUid, 
        toUid, 
        chatId: ctx.params.chatId, 
        messageId: ctx.params.messageId,
        title,
        body,
        senderName,
        text: text || "",
        mediaUrl: mediaUrl || "",
        type: "chat_message" // Add type to identify message type
      },
      android: { 
        priority: "high",
        // For Android: data-only messages with high priority
      },
      apns: { 
        headers: {
          "apns-priority": "10",
          "apns-push-type": "alert"
        },
        payload: { 
          aps: { 
            "content-available": 1, // Must use hyphen, not camelCase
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