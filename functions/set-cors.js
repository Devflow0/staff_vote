const admin = require("firebase-admin");
const fs = require("fs");

if (!fs.existsSync("./serviceAccountKey.json")) {
  console.error("❌ Error: Missing serviceAccountKey.json in functions directory.");
  process.exit(1);
}

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  storageBucket: "staff-vote.firebasestorage.app",
});

async function setCors() {
  try {
    const bucket = admin.storage().bucket();
    await bucket.setCorsConfiguration([
      {
        origin: ["*"],
        method: ["GET", "HEAD", "PUT", "POST", "DELETE"],
        responseHeader: ["*"],
        maxAgeSeconds: 3600,
      },
    ]);
    console.log("✅ Successfully configured CORS on staff-vote.firebasestorage.app!");
    process.exit(0);
  } catch (err) {
    console.error("❌ Error setting CORS:", err);
    process.exit(1);
  }
}

setCors();
