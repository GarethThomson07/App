import 'package:cloud_firestore/cloud_firestore.dart';

class Claim {
  const Claim({
    required this.id,
    required this.uid,
    required this.type,
    required this.subtype,
    required this.requestedPoints,
    required this.status,
    required this.details,
    required this.proof,
    required this.review,
  });

  final String id;
  final String uid;
  final String type;
  final String subtype;
  final int requestedPoints;
  final String status;
  final Map<String, dynamic> details;
  final Map<String, dynamic> proof;
  final Map<String, dynamic> review;

  factory Claim.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Claim(
      id: doc.id,
      uid: (data['uid'] as String?) ?? '',
      type: (data['type'] as String?) ?? 'breeding',
      subtype: (data['subtype'] as String?) ?? '',
      requestedPoints: (data['requestedPoints'] as num?)?.toInt() ?? 0,
      status: (data['status'] as String?) ?? 'pending',
      details: Map<String, dynamic>.from(data['details'] as Map? ?? {}),
      proof: Map<String, dynamic>.from(data['proof'] as Map? ?? {}),
      review: Map<String, dynamic>.from(data['review'] as Map? ?? {}),
    );
  }
}
