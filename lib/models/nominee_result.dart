import 'employee.dart';

/// An Employee joined with their live vote count — what the dashboard
/// actually renders. Never built from raw vote docs on the client; always
/// sourced from the server-maintained tally.
class NomineeResult {
  final Employee employee;
  final int votes;

  const NomineeResult({required this.employee, required this.votes});
}
