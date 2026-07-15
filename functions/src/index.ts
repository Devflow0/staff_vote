import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import * as functionsV1 from "firebase-functions/v1";

admin.initializeApp();
const db = admin.firestore();

/**
 * After an account is created, verify they are on the allowlist.
 * If not, delete the Firebase Auth user immediately.
 * If they are, materialize their `employees/{uid}` profile.
 */
export const provisionEmployee = functionsV1.auth.user().onCreate(async (user) => {
  const email = user.email?.toLowerCase().trim();
  if (!email) {
    await admin.auth().deleteUser(user.uid);
    return;
  }
  const allowDoc = await db.collection("employeeAllowlist").doc(email).get();
  if (!allowDoc.exists) {
    console.log(`Unauthorized signup attempt by ${email}. Deleting account.`);
    await admin.auth().deleteUser(user.uid);
    return;
  }
  const data = allowDoc.data();
  await db.collection("employees").doc(user.uid).set({
    name: data?.name ?? user.displayName ?? email.split("@")[0],
    email,
    department: data?.department ?? "",
    photoUrl: data?.photoUrl ?? null,
  });
});

/**
 * Safeguard #2 — The only way a vote can ever be written.
 *
 * Everything the client can't be trusted to enforce happens here,
 * server-side, inside one atomic transaction:
 *   - the caller must be signed in (real Firebase Auth user)
 *   - the voting period must actually be open right now
 *   - the nominee must actually be on this period's ballot
 *   - no voting for yourself
 *   - the vote doc ID is deterministic (`${periodId}_${uid}`), so a
 *     transaction can never create two votes for the same person in the
 *     same period — not "unlikely to", structurally cannot.
 *   - the tally increments in the *same* transaction as the vote write,
 *     so the live count can never drift from the actual vote documents.
 */
export const castVote = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Sign in to vote.");
  }
  const { periodId, nomineeId } = request.data as {
    periodId?: string;
    nomineeId?: string;
  };
  if (!periodId || !nomineeId) {
    throw new HttpsError("invalid-argument", "Missing periodId or nomineeId.");
  }
  if (nomineeId === uid) {
    throw new HttpsError("permission-denied", "You can't vote for yourself.");
  }

  const periodRef = db.collection("votingPeriods").doc(periodId);
  const voteRef = db.collection("votes").doc(`${periodId}_${uid}`);
  const tallyRef = db.collection("tallies").doc(periodId);
  const employeeRef = db.collection("employees").doc(uid);

  await db.runTransaction(async (tx) => {
    const [periodSnap, voteSnap, tallySnap, employeeSnap] = await Promise.all([
      tx.get(periodRef),
      tx.get(voteRef),
      tx.get(tallyRef),
      tx.get(employeeRef),
    ]);

    if (!employeeSnap.exists) {
      throw new HttpsError("permission-denied", "Only verified staff can vote.");
    }

    if (!periodSnap.exists) {
      throw new HttpsError("failed-precondition", "Voting period not found.");
    }
    const period = periodSnap.data()!;
    if (period.status !== "active") {
      throw new HttpsError("failed-precondition", "Voting isn't open right now.");
    }
    const now = admin.firestore.Timestamp.now();
    if (period.startAt && now.toMillis() < period.startAt.toMillis()) {
      throw new HttpsError("failed-precondition", "Voting hasn't started yet.");
    }
    if (period.endAt && now.toMillis() > period.endAt.toMillis()) {
      throw new HttpsError("failed-precondition", "Voting has closed.");
    }
    const nomineeIds: string[] = period.nomineeIds ?? [];
    if (!nomineeIds.includes(nomineeId)) {
      throw new HttpsError("invalid-argument", "That person isn't nominated.");
    }
    if (voteSnap.exists) {
      throw new HttpsError("already-exists", "You've already voted this period.");
    }

    tx.set(voteRef, {
      voterId: uid,
      nomineeId,
      periodId,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });

    const counts = (tallySnap.data()?.counts ?? {}) as Record<string, number>;
    counts[nomineeId] = (counts[nomineeId] ?? 0) + 1;
    tx.set(tallyRef, { counts }, { merge: true });
  });

  return { success: true };
});

/**
 * Convenience for the admin dashboard/console: flips the "current period"
 * pointer both apps watch. Gate this behind an admin custom claim — see
 * README for how to grant one via the Firebase CLI/Admin SDK.
 */
export const setPeriodStatus = onCall(async (request) => {
  if (!request.auth?.uid) {
    throw new HttpsError("unauthenticated", "Sign in to change period status.");
  }
  const { periodId, status } = request.data as {
    periodId?: string;
    status?: string;
  };
  const allowed = ["upcoming", "active", "reveal", "closed"];
  if (!periodId || !status || !allowed.includes(status)) {
    throw new HttpsError("invalid-argument", "Invalid periodId or status.");
  }
  await db.collection("votingPeriods").doc(periodId).set(
    { status },
    { merge: true }
  );
  await db.collection("meta").doc("currentPeriod").set({ periodId });
  return { success: true };
});

/**
 * Optional safety net: auto-close voting the moment endAt passes, even if
 * nobody manually flips the status. Runs every 5 minutes.
 */
export const autoCloseExpiredVoting = onSchedule("every 5 minutes", async () => {
  const now = admin.firestore.Timestamp.now();
  const snap = await db
    .collection("votingPeriods")
    .where("status", "==", "active")
    .where("endAt", "<=", now)
    .get();
  const batch = db.batch();
  snap.forEach((doc) => batch.update(doc.ref, { status: "closed" }));
  if (!snap.empty) await batch.commit();
});
