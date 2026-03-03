import 'package:cloud_firestore/cloud_firestore.dart';

class MemberProfile {
  const MemberProfile({
    required this.uid,
    required this.displayName,
    this.discordHandle,
    required this.role,
    required this.breederPoints,
    required this.plantPoints,
    required this.totalPoints,
    required this.awards,
  });

  final String uid;
  final String displayName;
  final String? discordHandle;
  final String role;
  final int breederPoints;
  final int plantPoints;
  final int totalPoints;
  final List<String> awards;

  bool get isAdmin => role == 'admin';

  factory MemberProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return MemberProfile(
      uid: doc.id,
      displayName: (data['displayName'] as String?) ?? '',
      discordHandle: data['discordHandle'] as String?,
      role: (data['role'] as String?) ?? 'member',
      breederPoints: (data['breederPoints'] as num?)?.toInt() ?? 0,
      plantPoints: (data['plantPoints'] as num?)?.toInt() ?? 0,
      totalPoints: (data['totalPoints'] as num?)?.toInt() ?? 0,
      awards: List<String>.from(data['awards'] as List? ?? const []),
    );
  }
}
