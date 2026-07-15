const admin = require("firebase-admin");
const fs = require("fs");

if (!fs.existsSync("./serviceAccountKey.json")) {
  console.error("❌ Error: Missing serviceAccountKey.json");
  console.error("1. Go to Firebase Console > Project Settings > Service Accounts");
  console.error("2. Click 'Generate new private key'");
  console.error("3. Save it inside the 'functions' folder as 'serviceAccountKey.json'");
  process.exit(1);
}

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: "staff-vote",
});

const uid = process.argv[2];
if (!uid) {
  console.error("Usage: node make-admin.js <USER_UID>");
  process.exit(1);
}

admin
  .auth()
  .setCustomUserClaims(uid, { admin: true })
  .then(async () => {
    const user = await admin.auth().getUser(uid);
    console.log(`✅ Successfully granted admin claim { admin: true } to:`);
    console.log(`   Email: ${user.email || "N/A"}`);
    console.log(`   UID:   ${uid}`);
    process.exit(0);
  })
  .catch((err) => {
    console.error("❌ Error setting admin claim:", err.message || err);
    process.exit(1);
  });
