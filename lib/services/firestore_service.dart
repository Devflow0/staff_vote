import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/employee.dart';
import '../models/nominee_result.dart';
import '../models/voting_period.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  // ---- Voting period -------------------------------------------------

  /// A single "current" doc the admin flips between periods, so both the
  /// phone and TV apps only ever need one listener to know what mode
  /// they're in.
  Stream<VotingPeriod?> currentPeriod() {
    return _db.collection('meta').doc('currentPeriod').snapshots().asyncExpand(
      (ptr) {
        final periodId = ptr.data()?['periodId'] as String?;
        if (periodId == null) return Stream.value(null);
        return watchPeriod(periodId);
      },
    );
  }

  Stream<VotingPeriod?> watchPeriod(String periodId) {
    return _db
        .collection('votingPeriods')
        .doc(periodId)
        .snapshots()
        .map((d) => d.exists ? VotingPeriod.fromDoc(d) : null);
  }

  // ---- Employees / nominees -------------------------------------------

  Future<Employee?> getEmployee(String uid) async {
    final doc = await _db.collection('employees').doc(uid).get();
    return doc.exists ? Employee.fromDoc(doc) : null;
  }

  Stream<Employee?> watchEmployee(String uid) {
    return _db
        .collection('employees')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? Employee.fromDoc(doc) : null);
  }

  Stream<List<Employee>> nominees(List<String> ids) {
    if (ids.isEmpty) {
      return _db
          .collection('employees')
          .snapshots()
          .map((s) => s.docs.map(Employee.fromDoc).toList());
    }
    // whereIn caps at 30 — plenty for a monthly nominee shortlist.
    return _db
        .collection('employees')
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .map((s) => s.docs.map(Employee.fromDoc).toList());
  }

  // ---- Live tallies (dashboard) ---------------------------------------

  /// Reads the server-aggregated tally doc — never raw vote documents —
  /// so the dashboard can only ever show what the Cloud Function computed.
  Stream<List<NomineeResult>> liveTally(String periodId, List<String> nomineeIds) {
    return _db
        .collection('tallies')
        .doc(periodId)
        .snapshots()
        .asyncMap((tallyDoc) async {
      final counts = Map<String, dynamic>.from(
        tallyDoc.data()?['counts'] ?? {},
      );
      if (nomineeIds.isEmpty) return <NomineeResult>[];
      final employeesSnap = await _db
          .collection('employees')
          .where(FieldPath.documentId, whereIn: nomineeIds)
          .get();
      final results = employeesSnap.docs.map((doc) {
        final e = Employee.fromDoc(doc);
        final votes = (counts[doc.id] ?? 0) as int;
        return NomineeResult(employee: e, votes: votes);
      }).toList()
        ..sort((a, b) => b.votes.compareTo(a.votes));
      return results;
    });
  }

  // ---- Casting a vote ---------------------------------------------------

  /// Routed through a callable Cloud Function on purpose: the client never
  /// writes votes or tallies directly. The function re-checks the voting
  /// window, the nominee list, and one-vote-per-person server-side, so
  /// nothing in this file is a trust boundary.
  Future<void> castVote({
    required String periodId,
    required String nomineeId,
  }) async {
    final callable = _functions.httpsCallable('castVote');
    await callable.call({'periodId': periodId, 'nomineeId': nomineeId});
  }

  /// Lets the ballot screen show "you already voted" without waiting on
  /// an error from castVote.
  Future<bool> hasVoted({required String periodId, required String uid}) async {
    final doc =
        await _db.collection('votes').doc('${periodId}_$uid').get();
    return doc.exists;
  }
}
