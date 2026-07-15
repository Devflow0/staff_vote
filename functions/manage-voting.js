const admin = require("firebase-admin");
const fs = require("fs");

if (!fs.existsSync("./serviceAccountKey.json")) {
  console.error("❌ Error: Missing serviceAccountKey.json");
  process.exit(1);
}

const serviceAccount = require("./serviceAccountKey.json");
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: "staff-vote",
});

const db = admin.firestore();

async function manageVoting() {
  const action = process.argv[2];
  const periodId = process.argv[3] || "2026-07"; // default period

  if (action === "open") {
    console.log(`🟢 Opening voting for period: ${periodId}...`);
    
    // 1. Create/Update the voting period document
    await db.collection("votingPeriods").doc(periodId).set({
      status: "active",
      // TODO: Replace these with the actual UIDs of the staff members who are nominated!
      nomineeIds: ["nominee1_uid", "nominee2_uid", "nominee3_uid"], 
    }, { merge: true });

    // 2. Tell the app which period is currently active
    await db.collection("meta").doc("currentPeriod").set({ periodId });
    console.log("✅ Voting is now OPEN!");

  } else if (action === "reveal") {
    const winnerId = process.argv[4];
    if (!winnerId) {
      console.error("❌ Error: Please provide the winner's UID. Example: node manage-voting.js reveal 2026-07 WINNER_UID");
      process.exit(1);
    }

    console.log(`🎉 Revealing winner for period: ${periodId}...`);
    await db.collection("votingPeriods").doc(periodId).set({
      status: "reveal",
      winnerId: winnerId,
      celebrationMessage: "Congratulations!"
    }, { merge: true });
    
    console.log("✅ Winner revealed on the TV dashboard!");

  } else {
    console.log("Usage:");
    console.log("  node manage-voting.js open [periodId]");
    console.log("  node manage-voting.js reveal [periodId] [winnerUid]");
  }
  
  process.exit(0);
}

manageVoting().catch(console.error);
