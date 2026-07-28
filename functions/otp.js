const { onCall, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const logger = require("firebase-functions/logger");

try {
  require("dotenv").config({ path: __dirname + "/.env" });
} catch (_) {}

const { config } = require("firebase-functions");

function env(key) {
  if (process.env.FUNCTIONS_EMULATOR === "true") {
    return process.env[key];
  }

  try {
    const cfg = config();

    switch (key) {
      case "TWILIO_ACCOUNT_SID":
        return cfg.twilio?.account_sid;
      case "TWILIO_AUTH_TOKEN":
        return cfg.twilio?.auth_token;
      case "TWILIO_WHATSAPP_NUMBER":
        return cfg.twilio?.whatsapp_number;
    }
  } catch (_) {}

  return process.env[key];
}

const accountSid = env("TWILIO_ACCOUNT_SID");
const authToken = env("TWILIO_AUTH_TOKEN");
const whatsappNumber = env("TWILIO_WHATSAPP_NUMBER");

const twilioClient = accountSid && authToken ? require("twilio")(accountSid, authToken) : null;

logger.info("OTP module loaded", {
  hasTwilioClient: !!twilioClient,
  hasWhatsappNumber: !!whatsappNumber,
  sidPrefix: accountSid ? accountSid.substring(0, 6) + "..." : "missing",
});

const TEST_OTPS = {
  "03332396714": "1234",
  "03330000001": "111111",
  "03330000002": "222222",
  "03330000003": "1234",
};

const memoryStore = {};

function digitsOnly(value) {
  return String(value).replace(/\D/g, "");
}

function toE164(phone) {
  let digits = digitsOnly(phone);

  if (digits.startsWith("00")) {
    digits = digits.slice(2);
  }

  if (digits.startsWith("0")) {
    return "+92" + digits.slice(1);
  }

  if (digits.startsWith("92") && digits.length === 12) {
    return "+" + digits;
  }

  if (digits.startsWith("3") && digits.length === 10) {
    return "+92" + digits;
  }

  return "+" + digits;
}

function toLocal(phone) {
  const e164 = toE164(phone);
  const digits = digitsOnly(e164);

  if (digits.startsWith("92") && digits.length === 12) {
    return "0" + digits.slice(2);
  }

  return digits;
}

function generateOtp() {
  return String(Math.floor(100000 + Math.random() * 900000));
}

function saveOtp(localPhone, otp, expiresAt) {
  memoryStore[localPhone] = { phone: localPhone, otp, expiresAt };
}

function getOtp(localPhone) {
  const entry = memoryStore[localPhone];

  if (!entry) return null;

  if (Date.now() > entry.expiresAt) {
    delete memoryStore[localPhone];
    return null;
  }

  return entry;
}

function deleteOtp(localPhone) {
  delete memoryStore[localPhone];
}

exports.sendOtpViaWhatsApp = onCall(
  async (request) => {
    try {
      const { phone } = request.data;

      if (!phone) {
        throw new HttpsError("invalid-argument", "Phone number is required");
      }

      const localPhone = toLocal(phone);
      const otp = generateOtp();
      const expiresAt = Date.now() + 5 * 60 * 1000;

      saveOtp(localPhone, otp, expiresAt);

      if (TEST_OTPS[localPhone]) {
        saveOtp(localPhone, TEST_OTPS[localPhone], expiresAt);

        logger.info("Dev OTP stored for test number", { phone: localPhone });

        return { success: true, channel: "dev" };
      }

      if (!twilioClient) {
        throw new HttpsError("internal", "Twilio is not configured. Set TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN.");
      }

      const e164Phone = toE164(phone);
      const toNumber = "whatsapp:" + e164Phone;

      try {
        await twilioClient.messages.create({
          body: "Your Paani Dost verification code is: " + otp + "\n\nThis code expires in 5 minutes.",
          from: whatsappNumber,
          to: toNumber,
        });
      } catch (twilioError) {
        logger.error("Twilio send error", { error: twilioError });
        throw new HttpsError(
          "internal",
          "Failed to send WhatsApp OTP. Make sure the number is registered with the Twilio WhatsApp sandbox.",
        );
      }

      try {
        const db = admin.firestore();

        await db.collection("otpCodes").doc(localPhone).set({
          phone: localPhone,
          otp,
          expiresAt,
          createdAt: new Date().toISOString(),
        });
      } catch (dbError) {
        logger.warn("Could not persist OTP to Firestore, using in-memory only", { error: dbError });
      }

      logger.info("WhatsApp OTP sent", { phone: localPhone });

      return { success: true, channel: "whatsapp" };
    } catch (error) {
      logger.error("sendOtpViaWhatsApp error", {
        message: error.message,
        stack: error.stack,
        code: error.code,
        status: error.status,
      });

      if (error instanceof HttpsError) {
        throw error;
      }

      throw new HttpsError("internal", error.message || "WhatsApp OTP send failed.");
    }
  },
);

exports.verifyOtpViaWhatsApp = onCall(
  async (request) => {
    try {
      const { phone, code } = request.data;

      if (!phone || !code) {
        throw new HttpsError("invalid-argument", "Phone number and OTP code are required");
      }

      const localPhone = toLocal(phone);
      const cleanCode = String(code).trim();

      const stored = getOtp(localPhone);

      if (!stored) {
        let verifiedFromDb = false;

        try {
          const db = admin.firestore();
          const otpDoc = await db.collection("otpCodes").doc(localPhone).get();

          if (otpDoc.exists) {
            const otpData = otpDoc.data();

            if (otpData && Date.now() <= otpData.expiresAt && String(otpData.otp).trim() === cleanCode) {
              verifiedFromDb = true;

              await db.collection("otpCodes").doc(localPhone).delete();
            } else if (otpData && Date.now() > otpData.expiresAt) {
              await db.collection("otpCodes").doc(localPhone).delete();

              throw new HttpsError("deadline-exceeded", "OTP has expired. Request a new code.");
            }
          }
        } catch (dbError) {
          if (dbError.message && dbError.message.includes("OTP has expired")) {
            throw dbError;
          }

          logger.warn("OTP check from Firestore failed", { error: dbError });
        }

        if (!verifiedFromDb) {
          throw new HttpsError("invalid-argument", "Invalid or expired OTP. Request a new code.");
        }
      } else if (stored.otp !== cleanCode) {
        throw new HttpsError("invalid-argument", "Invalid OTP code. Try again.");
      }

      deleteOtp(localPhone);

      let uid = "phone_" + localPhone;
      let customToken;

      try {
        customToken = await admin.auth().createCustomToken(uid);
      } catch (authError) {
        logger.error("Custom token creation failed", { error: authError });
        throw new HttpsError(
          "unavailable",
          "Authentication service unavailable. Make sure Firebase Auth emulator is running (firebase emulators:start).",
        );
      }

      try {
        const db = admin.firestore();

        await db.collection("users").doc(localPhone).set(
          {
            authUid: uid,
            phoneE164: toE164(phone),
          },
          { merge: true },
        );
      } catch (dbError) {
        logger.warn("Could not update Firestore user record", { error: dbError });
      }

      logger.info("OTP verified, custom token created", { phone: localPhone, uid });

      return { success: true, token: customToken, uid };
    } catch (error) {
      logger.error("verifyOtpViaWhatsApp error", { error });

      if (error instanceof HttpsError) {
        throw error;
      }

      throw new HttpsError("internal", error.message || "OTP verification failed.");
    }
  },
);
