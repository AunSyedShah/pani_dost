const { onCall, onRequest, HttpsError } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const logger = require("firebase-functions/logger");
const crypto = require("crypto");

try {
  require("dotenv").config({ path: __dirname + "/.env" });
} catch (_) {}

const JAZZCASH_SANDBOX_API = "https://sandbox.jazzcash.com.pk/";
const JAZZCASH_PRODUCTION_API = "https://payments.jazzcash.com.pk/";

const JAZZCASH_MERCHANT_ID = process.env.JAZZCASH_MERCHANT_ID || "";
const JAZZCASH_PASSWORD = process.env.JAZZCASH_PASSWORD || "";
const JAZZCASH_SHARED_SECRET = process.env.JAZZCASH_SHARED_SECRET || "";
const JAZZCASH_RETURN_URL = process.env.JAZZCASH_RETURN_URL || "";
const JAZZCASH_IS_SANDBOX = process.env.JAZZCASH_IS_SANDBOX !== "false";

function isConfigured() {
  return !!(JAZZCASH_MERCHANT_ID && JAZZCASH_PASSWORD && JAZZCASH_SHARED_SECRET);
}

function digitsOnly(value) {
  return String(value).replace(/\D/g, "");
}

function toE164(phone) {
  let digits = digitsOnly(phone);
  if (digits.startsWith("00")) digits = digits.slice(2);
  if (digits.startsWith("0")) return "+92" + digits.slice(1);
  if (digits.startsWith("92") && digits.length === 12) return "+" + digits;
  if (digits.startsWith("3") && digits.length === 10) return "+92" + digits;
  return "+" + digits;
}

function toLocal(phone) {
  const e164 = toE164(phone);
  const digits = digitsOnly(e164);
  if (digits.startsWith("92") && digits.length === 12) return "0" + digits.slice(2);
  return digits;
}

function formatDateTime(date) {
  const y = date.getFullYear();
  const M = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  const h = String(date.getHours()).padStart(2, "0");
  const m = String(date.getMinutes()).padStart(2, "0");
  const s = String(date.getSeconds()).padStart(2, "0");
  return `${y}${M}${d}${h}${m}${s}`;
}

function generateTxnRefNo() {
  const now = new Date();
  const ts = formatDateTime(now);
  const random = String(Math.floor(Math.random() * 10000)).padStart(4, "0");
  return `WT${ts}${random}`;
}

function generateSecureHash(params, sharedSecret) {
  const keys = Object.keys(params).filter((k) => k.startsWith("pp_") || k.startsWith("ppmpf_"));
  keys.sort();

  let message = "";
  for (const key of keys) {
    const value = params[key];
    if (value !== null && value !== undefined && value !== "") {
      message += String(value) + "&";
    }
  }

  if (message.endsWith("&")) {
    message = message.slice(0, -1);
  }

  message = sharedSecret + "&" + message;

  const hmac = crypto.createHmac("sha256", sharedSecret);
  hmac.update(message, "utf8");
  return hmac.digest("hex").toUpperCase();
}

async function callJazzCashApi(endpoint, payload) {
  const baseUrl = JAZZCASH_IS_SANDBOX ? JAZZCASH_SANDBOX_API : JAZZCASH_PRODUCTION_API;
  const url = baseUrl + endpoint;

  logger.info("Calling JazzCash API", { url, hasPayload: !!payload });

  try {
    const response = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });

    const data = await response.json();
    logger.info("JazzCash API response", { responseCode: data.pp_ResponseCode || data.responseCode });
    return data;
  } catch (error) {
    logger.error("JazzCash API call failed", { error: error.message });
    throw error;
  }
}

exports.initiateJazzCashPayment = onCall(
  async (request) => {
    try {
      if (!isConfigured()) {
        throw new HttpsError(
          "failed-precondition",
          "JazzCash is not configured. Set JAZZCASH_MERCHANT_ID, JAZZCASH_PASSWORD, and JAZZCASH_SHARED_SECRET in .env."
        );
      }

      const { amount, customerPhone, customerName, orderId, billReference, description } = request.data;

      if (!amount || amount <= 0) {
        throw new HttpsError("invalid-argument", "Valid amount is required (in paisa).");
      }

      if (!customerPhone) {
        throw new HttpsError("invalid-argument", "Customer phone number is required.");
      }

      if (!orderId) {
        throw new HttpsError("invalid-argument", "Order ID is required.");
      }

      const now = new Date();
      const expiry = new Date(now.getTime() + 30 * 60 * 1000);
      const localPhone = toLocal(customerPhone);
      const txnRefNo = `WT${orderId.replace(/\D/g, "").slice(-16)}`;

      const params = {
        pp_Version: "1.1",
        pp_TxnType: "MWALLET",
        pp_Language: "EN",
        pp_MerchantID: JAZZCASH_MERCHANT_ID,
        pp_Password: JAZZCASH_PASSWORD,
        pp_BankID: "TBANK",
        pp_ProductID: "RETL",
        pp_TxnRefNo: txnRefNo,
        pp_Amount: String(amount),
        pp_TxnCurrency: "PKR",
        pp_TxnDateTime: formatDateTime(now),
        pp_TxnExpiryDateTime: formatDateTime(expiry),
        pp_BillReference: billReference || orderId,
        pp_Description: description || `Paani Dost Order ${orderId}`,
        pp_ReturnURL: JAZZCASH_RETURN_URL,
        pp_MobileNumber: localPhone,
        pp_CNIC: "",
        pp_SecureHash: "",
        ppmpf_1: "1",
        ppmpf_2: "2",
        ppmpf_3: "3",
        ppmpf_4: "4",
        ppmpf_5: "5",
      };

      params.pp_SecureHash = generateSecureHash(params, JAZZCASH_SHARED_SECRET);

      logger.info("Initiating JazzCash payment", {
        txnRefNo,
        amount,
        customerPhone: localPhone,
        orderId,
      });

      const result = await callJazzCashApi("", params);

      const responseCode = result.pp_ResponseCode || result.responseCode || "999";
      const responseMessage = result.pp_ResponseMessage || result.responseMessage || "Unknown error";
      const isSuccess = responseCode === "000";

      try {
        const db = admin.firestore();
        await db.collection("payments").doc(txnRefNo).set({
          orderId,
          txnRefNo,
          amount,
          customerPhone: localPhone,
          customerName: customerName || "",
          status: isSuccess ? "initiated" : "failed",
          responseCode,
          responseMessage,
          rawResponse: result,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
        });
      } catch (dbError) {
        logger.warn("Could not save payment record to Firestore", { error: dbError });
      }

      logger.info("JazzCash payment initiation result", { responseCode, isSuccess });

      return {
        success: isSuccess,
        transactionRef: txnRefNo,
        responseCode,
        responseMessage,
        paymentStatus: isSuccess ? "initiated" : "failed",
      };
    } catch (error) {
      logger.error("initiateJazzCashPayment error", {
        message: error.message,
        stack: error.stack,
      });

      if (error instanceof HttpsError) {
        throw error;
      }

      throw new HttpsError("internal", error.message || "JazzCash payment initiation failed.");
    }
  }
);

exports.verifyJazzCashPayment = onCall(
  async (request) => {
    try {
      const { transactionRef, orderId } = request.data;

      if (!transactionRef && !orderId) {
        throw new HttpsError("invalid-argument", "Transaction reference or order ID is required.");
      }

      let paymentRecord = null;

      try {
        const db = admin.firestore();
        let query = db.collection("payments");

        if (transactionRef) {
          const doc = await query.doc(transactionRef).get();
          if (doc.exists) paymentRecord = { id: doc.id, ...doc.data() };
        } else if (orderId) {
          const snapshot = await query.where("orderId", "==", orderId).orderBy("createdAt", "desc").limit(1).get();
          if (!snapshot.empty) {
            const doc = snapshot.docs[0];
            paymentRecord = { id: doc.id, ...doc.data() };
          }
        }
      } catch (dbError) {
        logger.warn("Could not query payment record from Firestore", { error: dbError });
      }

      if (!paymentRecord) {
        return {
          success: false,
          exists: false,
          message: "Payment record not found. Transaction may not have been initiated.",
        };
      }

      return {
        success: paymentRecord.status === "completed" || paymentRecord.status === "initiated",
        exists: true,
        paymentStatus: paymentRecord.status || "unknown",
        responseCode: paymentRecord.responseCode || "",
        responseMessage: paymentRecord.responseMessage || "",
        transactionRef: paymentRecord.txnRefNo || paymentRecord.id,
        amount: paymentRecord.amount || 0,
        orderId: paymentRecord.orderId,
      };
    } catch (error) {
      logger.error("verifyJazzCashPayment error", { error: error.message });

      if (error instanceof HttpsError) throw error;
      throw new HttpsError("internal", error.message || "Payment verification failed.");
    }
  }
);

exports.jazzcashIpnWebhook = onRequest(
  { cors: true },
  async (req, res) => {
    try {
      logger.info("JazzCash IPN webhook received", {
        method: req.method,
        contentType: req.headers["content-type"],
      });

      const data = req.body || {};

      const txnRefNo = data.pp_TxnRefNo || "";
      const responseCode = data.pp_ResponseCode || "";
      const responseMessage = data.pp_ResponseMessage || "";

      if (!txnRefNo) {
        logger.error("IPN webhook missing transaction reference");
        res.status(400).send("Missing transaction reference");
        return;
      }

      const isSuccess = responseCode === "000";
      const status = isSuccess ? "completed" : "failed";

      try {
        const db = admin.firestore();
        const paymentRef = db.collection("payments").doc(txnRefNo);
        const paymentDoc = await paymentRef.get();

        if (paymentDoc.exists) {
          const paymentData = paymentDoc.data();
          await paymentRef.update({
            status,
            responseCode,
            responseMessage,
            rawIpnResponse: data,
            completedAt: isSuccess ? new Date().toISOString() : null,
            updatedAt: new Date().toISOString(),
          });

          if (isSuccess && paymentData?.orderId) {
            const orderRef = db.collection("orders").doc(paymentData.orderId);
            const orderDoc = await orderRef.get();

            if (orderDoc.exists) {
              await orderRef.update({
                paymentStatus: "Paid",
                paymentTxnRef: txnRefNo,
                paymentConfirmedAt: new Date().toISOString(),
                updatedAt: new Date().toISOString(),
              });

              await db.collection("notifications").add({
                title: "Payment Confirmed",
                message: `Payment of Rs. ${paymentData.amount / 100} confirmed for order ${paymentData.orderId}.`,
                type: "payment_confirmed",
                recipientRole: "admin",
                recipientUserId: "all",
                orderId: paymentData.orderId,
                isRead: false,
                createdAt: new Date().toISOString(),
              });
            }
          }
        } else {
          await paymentRef.set({
            txnRefNo,
            status,
            responseCode,
            responseMessage,
            rawIpnResponse: data,
            createdAt: new Date().toISOString(),
            updatedAt: new Date().toISOString(),
          });
        }
      } catch (dbError) {
        logger.error("IPN webhook: Failed to update Firestore", { error: dbError });
      }

      res.status(200).send("000 IPN received successfully");
    } catch (error) {
      logger.error("jazzcashIpnWebhook error", { error: error.message });
      res.status(500).send("999 Internal server error");
    }
  }
);
