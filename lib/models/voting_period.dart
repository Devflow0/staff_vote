import 'package:cloud_firestore/cloud_firestore.dart';

/// Drives which mode the TV dashboard renders in, and whether the mobile
/// app shows the ballot or a "come back later" state.
enum VotingStatus {
  upcoming, // nominees set, voting not open yet — dashboard shows slideshow
  active, // voting open — dashboard shows live leaderboard
  reveal, // voting closed, winner announced — dashboard shows celebration
  closed; // fully wrapped up — dashboard falls back to slideshow

  static VotingStatus fromString(String? s) => VotingStatus.values.firstWhere(
        (v) => v.name == s,
        orElse: () => VotingStatus.upcoming,
      );
}

class VotingPeriod {
  final String id; // e.g. "2026-07"
  final VotingStatus status;
  final List<String> nomineeIds;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? winnerId;
  final String? celebrationVideoUrl;
  final String? celebrationMessage;

  const VotingPeriod({
    required this.id,
    required this.status,
    required this.nomineeIds,
    this.startAt,
    this.endAt,
    this.winnerId,
    this.celebrationVideoUrl,
    this.celebrationMessage,
  });

  factory VotingPeriod.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return VotingPeriod(
      id: doc.id,
      status: VotingStatus.fromString(d['status']),
      nomineeIds: List<String>.from(d['nomineeIds'] ?? const []),
      startAt: (d['startAt'] as Timestamp?)?.toDate(),
      endAt: (d['endAt'] as Timestamp?)?.toDate(),
      winnerId: d['winnerId'],
      celebrationVideoUrl: d['celebrationVideoUrl'],
      celebrationMessage: d['celebrationMessage'],
    );
  }
}
