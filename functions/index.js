// index.js (Firebase Cloud Functions)

const functions = require("firebase-functions");
const axios = require("axios");

// ✅ HTTPS Callable Function to send SMS
exports.sendSms = functions.https.onCall(async (data, context) => {
  const phone = data.phone;
  const message = data.message;

  // Validate input
  if (!phone || !message) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Phone and message are required"
    );
  }

  try {
    // Call Fast2SMS API
    const response = await axios.post(
      "https://www.fast2sms.com/dev/bulkV2",
      {
        route: "v3",
        sender_id: "TXTIND",
        message: message,
        language: "english",
        numbers: phone,
      },
      {
        headers: {
          authorization: "p5dY4P16BXxDGartMwA9S3sTiCg8ElmZORknIvVKeJNWo0hcjQ79wTcRenMSNAouy1HhVgxWEtUZ6kld", // 🔑 Replace with your API key
          "Content-Type": "application/json",
        },
      }
    );

    // Success response
    return {
      success: true,
      data: response.data,
    };
  } catch (error) {
    console.error("SMS Error:", error.response?.data || error.message);
    throw new functions.https.HttpsError(
      "unknown",
      error.message,
      error.response?.data
    );
  }
});
