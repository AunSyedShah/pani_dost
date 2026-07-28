const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { setGlobalOptions } = require("firebase-functions/v2");
const logger = require("firebase-functions/logger");
const admin = require("firebase-admin");

admin.initializeApp();

setGlobalOptions({
  region: "asia-south1",
  maxInstances: 10,
});

const otp = require("./otp");
exports.sendOtpViaWhatsApp = otp.sendOtpViaWhatsApp;
exports.verifyOtpViaWhatsApp = otp.verifyOtpViaWhatsApp;

const payment = require("./payment");
exports.initiateJazzCashPayment = payment.initiateJazzCashPayment;
exports.verifyJazzCashPayment = payment.verifyJazzCashPayment;
exports.jazzcashIpnWebhook = payment.jazzcashIpnWebhook;

const USER_ROLE_CUSTOMER = "customer";
const USER_ROLE_DRIVER = "driver";
const USER_ROLE_ADMIN = "admin";

function toStringValue(value) {
  if (value === null || value === undefined) {
    return "";
  }

  return String(value);
}

function cleanToken(token) {
  return toStringValue(token).trim();
}

function uniqueTokenItems(items) {
  const seen = new Set();
  const unique = [];

  for (const item of items) {
    const token = cleanToken(item.token);

    if (!token || seen.has(token)) {
      continue;
    }

    seen.add(token);

    unique.push({
      userId: item.userId,
      token,
    });
  }

  return unique;
}

function chunkArray(items, size) {
  const chunks = [];

  for (let index = 0; index < items.length; index += size) {
    chunks.push(items.slice(index, index + size));
  }

  return chunks;
}

function collectTokensFromUserDoc(doc) {
  if (!doc.exists) {
    return [];
  }

  const data = doc.data() || {};
  const userId = doc.id;
  const tokens = [];

  const mainToken = cleanToken(data.fcmToken);

  if (mainToken) {
    tokens.push({
      userId,
      token: mainToken,
    });
  }

  if (Array.isArray(data.fcmTokens)) {
    for (const token of data.fcmTokens) {
      const clean = cleanToken(token);

      if (clean) {
        tokens.push({
          userId,
          token: clean,
        });
      }
    }
  }

  return tokens;
}

async function getRecipientTokenItems(db, notification) {
  const recipientRole = toStringValue(notification.recipientRole);
  const recipientUserId = toStringValue(notification.recipientUserId);

  const usersRef = db.collection("users");

  let tokenItems = [];

  if (recipientRole === USER_ROLE_ADMIN) {
    const snapshot = await usersRef
      .where("role", "==", USER_ROLE_ADMIN)
      .where("isApproved", "==", true)
      .get();

    snapshot.forEach((doc) => {
      tokenItems = tokenItems.concat(collectTokensFromUserDoc(doc));
    });

    return uniqueTokenItems(tokenItems);
  }

  if (recipientRole === USER_ROLE_DRIVER) {
    const isBroadcast =
      !recipientUserId ||
      recipientUserId === "all" ||
      recipientUserId === "broadcast";

    if (isBroadcast) {
      const snapshot = await usersRef
        .where("role", "==", USER_ROLE_DRIVER)
        .where("isApproved", "==", true)
        .get();

      snapshot.forEach((doc) => {
        tokenItems = tokenItems.concat(collectTokensFromUserDoc(doc));
      });

      return uniqueTokenItems(tokenItems);
    }

    const driverDoc = await usersRef.doc(recipientUserId).get();

    return uniqueTokenItems(collectTokensFromUserDoc(driverDoc));
  }

  if (recipientRole === USER_ROLE_CUSTOMER) {
    if (!recipientUserId || recipientUserId === "all") {
      logger.warn("Customer notification skipped because recipientUserId is missing.");
      return [];
    }

    const customerDoc = await usersRef.doc(recipientUserId).get();

    return uniqueTokenItems(collectTokensFromUserDoc(customerDoc));
  }

  logger.warn("Unknown notification recipientRole", {
    recipientRole,
    recipientUserId,
  });

  return [];
}

async function removeInvalidToken(db, userId, token, errorCode) {
  if (!userId || !token) {
    return;
  }

  const invalidCodes = new Set([
    "messaging/registration-token-not-registered",
    "messaging/invalid-registration-token",
  ]);

  if (!invalidCodes.has(errorCode)) {
    return;
  }

  logger.warn("Removing invalid FCM token", {
    userId,
    errorCode,
  });

  await db.collection("users").doc(userId).set(
    {
      fcmToken: admin.firestore.FieldValue.delete(),
      fcmInvalidatedAtIso: new Date().toISOString(),
    },
    {
      merge: true,
    },
  );
}

exports.sendPushOnNotificationCreate = onDocumentCreated(
  "notifications/{notificationId}",
  async (event) => {
    const snapshot = event.data;

    if (!snapshot) {
      logger.warn("Notification snapshot missing.");
      return null;
    }

    const db = admin.firestore();
    const notificationId = event.params.notificationId;
    const notification = snapshot.data() || {};

    const title = toStringValue(notification.title) || "Paani Dost";
    const body =
      toStringValue(notification.message) ||
      "You have a new Paani Dost update.";

    const orderId = toStringValue(notification.orderId);
    const type = toStringValue(notification.type);
    const recipientRole = toStringValue(notification.recipientRole);
    const recipientUserId = toStringValue(notification.recipientUserId);

    logger.info("Preparing push notification", {
      notificationId,
      title,
      recipientRole,
      recipientUserId,
      orderId,
      type,
    });

    try {
      const tokenItems = await getRecipientTokenItems(db, notification);

      if (tokenItems.length === 0) {
        await snapshot.ref.set(
          {
            pushStatus: "no_tokens",
            pushTokenCount: 0,
            pushSuccessCount: 0,
            pushFailureCount: 0,
            pushUpdatedAtIso: new Date().toISOString(),
          },
          {
            merge: true,
          },
        );

        logger.warn("No FCM tokens found for notification", {
          notificationId,
          recipientRole,
          recipientUserId,
        });

        return null;
      }

      let totalSuccess = 0;
      let totalFailure = 0;

      const batches = chunkArray(tokenItems, 500);

      for (const batch of batches) {
        const tokens = batch.map((item) => item.token);

        const response = await admin.messaging().sendEachForMulticast({
          tokens,
          notification: {
            title,
            body,
          },
          data: {
            notificationId,
            title,
            body,
            orderId,
            type,
            recipientRole,
            recipientUserId,
            click_action: "FLUTTER_NOTIFICATION_CLICK",
          },
          android: {
            priority: "high",
            notification: {
              sound: "default",
            },
          },
          apns: {
            payload: {
              aps: {
                sound: "default",
              },
            },
          },
          webpush: {
            notification: {
              title,
              body,
              icon: "/icons/Icon-192.png",
              badge: "/icons/Icon-192.png",
            },
            fcmOptions: {
              link: "/",
            },
          },
        });

        totalSuccess += response.successCount;
        totalFailure += response.failureCount;

        const cleanupPromises = [];

        response.responses.forEach((sendResponse, index) => {
          if (sendResponse.success) {
            return;
          }

          const errorCode = sendResponse.error
            ? sendResponse.error.code
            : "unknown";

          logger.warn("Push send failed", {
            notificationId,
            userId: batch[index].userId,
            errorCode,
          });

          cleanupPromises.push(
            removeInvalidToken(
              db,
              batch[index].userId,
              batch[index].token,
              errorCode,
            ),
          );
        });

        await Promise.all(cleanupPromises);
      }

      await snapshot.ref.set(
        {
          pushStatus: totalFailure === 0 ? "sent" : "partially_sent",
          pushTokenCount: tokenItems.length,
          pushSuccessCount: totalSuccess,
          pushFailureCount: totalFailure,
          pushedAtIso: new Date().toISOString(),
          pushUpdatedAtIso: new Date().toISOString(),
        },
        {
          merge: true,
        },
      );

      logger.info("Push notification completed", {
        notificationId,
        totalTokens: tokenItems.length,
        totalSuccess,
        totalFailure,
      });

      return null;
    } catch (error) {
      logger.error("sendPushOnNotificationCreate error", {
        notificationId,
        error,
      });

      await snapshot.ref.set(
        {
          pushStatus: "error",
          pushError: error.message || String(error),
          pushUpdatedAtIso: new Date().toISOString(),
        },
        {
          merge: true,
        },
      );

      return null;
    }
  },
);