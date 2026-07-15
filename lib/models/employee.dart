import 'package:cloud_firestore/cloud_firestore.dart';

class Employee {
  final String id; // Firestore doc id == Firebase Auth uid
  final String name;
  final String email;
  final String department;
  final String? photoUrl;

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    this.photoUrl,
  });

  factory Employee.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Employee(
      id: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      department: d['department'] ?? '',
      photoUrl: d['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'department': department,
        'photoUrl': photoUrl,
      };
}
