const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

/**
 * Triggered when a new exchange request is created.
 * Sends an FCM push notification to the receiver student's device.
 */
exports.onExchangeRequestCreated = functions.firestore
  .document("exchangeRequests/{requestId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (!data) return;

    const receiverId = data.receiverId;
    const senderName = data.senderName || "A student";
    const offeredSkill = data.offeredSkillName || "a skill";
    const requestedSkill = data.requestedSkillName || "your skill";

    // Lookup receiver's FCM device token
    const userDoc = await db.collection("users").doc(receiverId).get();
    const fcmToken = userDoc.data()?.fcmToken;

    if (fcmToken) {
      const message = {
        token: fcmToken,
        notification: {
          title: "New Skill Exchange Request! 🎓",
          body: `${senderName} wants to teach "${offeredSkill}" in exchange for "${requestedSkill}".`,
        },
        data: {
          type: "new_request",
          relatedId: snap.id,
        },
      };

      try {
        await messaging.send(message);
      } catch (err) {
        console.error("FCM dispatch error:", err);
      }
    }
  });

/**
 * Triggered when a chat message is written.
 * Sends push notification to the other participant.
 */
exports.onChatMessageCreated = functions.firestore
  .document("conversations/{convId}/messages/{msgId}")
  .onCreate(async (snap, context) => {
    const messageData = snap.data();
    const convId = context.params.convId;
    if (!messageData) return;

    const convDoc = await db.collection("conversations").doc(convId).get();
    const convData = convDoc.data();
    if (!convData) return;

    const participants = convData.participantIds || [];
    const recipientId = participants.find((id) => id !== messageData.senderId);

    if (recipientId) {
      const recipientDoc = await db.collection("users").doc(recipientId).get();
      const fcmToken = recipientDoc.data()?.fcmToken;
      const senderDoc = await db.collection("users").doc(messageData.senderId).get();
      const senderName = senderDoc.data()?.fullName || "Study Partner";

      if (fcmToken) {
        const payload = {
          token: fcmToken,
          notification: {
            title: `Message from ${senderName}`,
            body: messageData.text.length > 80
              ? messageData.text.substring(0, 80) + "..."
              : messageData.text,
          },
          data: {
            type: "new_message",
            relatedId: convId,
          },
        };

        try {
          await messaging.send(payload);
        } catch (err) {
          console.error("FCM message dispatch error:", err);
        }
      }
    }
  });

/**
 * Triggered when both participants confirm exchange completion.
 * Unlocks mutual peer review capability.
 */
exports.onExchangeCompleted = functions.firestore
  .document("exchanges/{exchangeId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status !== "completed" && after.status === "completed") {
      const studentOneId = after.studentOneId;
      const studentTwoId = after.studentTwoId;

      console.log(`Exchange ${context.params.exchangeId} completed between ${studentOneId} and ${studentTwoId}.`);
    }
  });
