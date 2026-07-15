import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/employee.dart';
import '../models/nominee_result.dart';
import '../models/voting_period.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

final authServiceProvider = Provider((ref) => AuthService());
final firestoreServiceProvider = Provider((ref) => FirestoreService());

/// Null while signed out.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentEmployeeProvider = FutureProvider<Employee?>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;
  return ref.watch(firestoreServiceProvider).getEmployee(user.uid);
});

/// Checks if the current user has the `{ admin: true }` custom claim.
final isAdminProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return false;
  final token = await user.getIdTokenResult(true);
  return token.claims?['admin'] == true;
});

/// Manages the theme preference (Light / Dark / System).
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark); // defaults to dark

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

/// The single source of truth both apps watch to decide what to render.
final currentPeriodProvider = StreamProvider<VotingPeriod?>((ref) {
  return ref.watch(firestoreServiceProvider).currentPeriod();
});

final nomineesProvider = StreamProvider<List<Employee>>((ref) {
  final period = ref.watch(currentPeriodProvider).valueOrNull;
  if (period == null) return Stream.value(const []);
  return ref.watch(firestoreServiceProvider).nominees(period.nomineeIds);
});

final liveTallyProvider = StreamProvider<List<NomineeResult>>((ref) {
  final period = ref.watch(currentPeriodProvider).valueOrNull;
  if (period == null) return Stream.value(const []);
  return ref
      .watch(firestoreServiceProvider)
      .liveTally(period.id, period.nomineeIds);
});

final hasVotedProvider = FutureProvider<bool>((ref) async {
  final period = ref.watch(currentPeriodProvider).valueOrNull;
  final user = ref.watch(authStateProvider).valueOrNull;
  if (period == null || user == null) return false;
  return ref
      .watch(firestoreServiceProvider)
      .hasVoted(periodId: period.id, uid: user.uid);
});

