import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../config/app_config.dart';
import '../models/claim.dart';
import '../models/member_profile.dart';

class FirestoreService {
  FirestoreService._();

  static final instance = FirestoreService._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get members => _db.collection('members');
  CollectionReference<Map<String, dynamic>> get announcements => _db.collection('announcements');
  CollectionReference<Map<String, dynamic>> get claims => _db.collection('claims');
  CollectionReference<Map<String, dynamic>> get transactions => _db.collection('transactions');
  CollectionReference<Map<String, dynamic>> get awards => _db.collection('awards');

  Stream<MemberProfile?> watchMyProfile() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return members.doc(uid).snapshots().map((d) => d.exists ? MemberProfile.fromDoc(d) : null);
  }

  Future<void> createMemberProfile({
    required String uid,
    required String displayName,
    String? discordHandle,
  }) {
    return members.doc(uid).set({
      'displayName': displayName,
      'discordHandle': discordHandle,
      'role': 'member',
      'breederPoints': 0,
      'plantPoints': 0,
      'totalPoints': 0,
      'awards': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOwnProfile({required String uid, required String displayName, String? discordHandle}) {
    return members.doc(uid).update({
      'displayName': displayName,
      'discordHandle': discordHandle,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchAnnouncements() {
    return announcements.orderBy('pinned', descending: true).orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> postAnnouncement({required String title, required String body, required String adminUid}) {
    return announcements.add({
      'title': title,
      'body': body,
      'pinned': false,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': adminUid,
    });
  }

  Future<void> submitClaim(Map<String, dynamic> payload) => claims.add(payload);

  Stream<List<Claim>> watchMyClaims(String uid) {
    return claims.where('uid', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map(Claim.fromDoc).toList(),
        );
  }

  Stream<List<Claim>> watchPendingClaims({String? type}) {
    Query<Map<String, dynamic>> q = claims.where('status', isEqualTo: 'pending');
    if (type != null && type.isNotEmpty) q = q.where('type', isEqualTo: type);
    return q.orderBy('createdAt', descending: true).snapshots().map((s) => s.docs.map(Claim.fromDoc).toList());
  }

  Query<Map<String, dynamic>> leaderboardQuery(String type) {
    switch (type) {
      case 'breeding':
        return members.orderBy('breederPoints', descending: true).limit(50);
      case 'plant':
        return members.orderBy('plantPoints', descending: true).limit(50);
      default:
        return members.orderBy('totalPoints', descending: true).limit(50);
    }
  }

  Future<void> rejectClaim({
    required String claimId,
    required String adminUid,
    required String reason,
  }) async {
    final batch = _db.batch();
    batch.update(claims.doc(claimId), {
      'status': 'rejected',
      'review': {
        'reviewedBy': adminUid,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reason': reason,
        'finalPoints': 0,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> approveClaim({
    required Claim claim,
    required String adminUid,
    required int finalPoints,
  }) async {
    await _db.runTransaction((txn) async {
      final memberRef = members.doc(claim.uid);
      final claimRef = claims.doc(claim.id);
      final txRef = transactions.doc();

      final memberSnap = await txn.get(memberRef);
      if (!memberSnap.exists) throw Exception('Member not found');
      final member = memberSnap.data()!;
      final breeder = (member['breederPoints'] as num?)?.toInt() ?? 0;
      final plant = (member['plantPoints'] as num?)?.toInt() ?? 0;
      final awardsList = List<String>.from(member['awards'] as List? ?? []);

      final isBreeding = claim.type == 'breeding';
      final newBreeder = isBreeding ? breeder + finalPoints : breeder;
      final newPlant = isBreeding ? plant : plant + finalPoints;
      final newTotal = newBreeder + newPlant;

      txn.update(claimRef, {
        'status': 'approved',
        'review': {
          'reviewedBy': adminUid,
          'reviewedAt': FieldValue.serverTimestamp(),
          'reason': null,
          'finalPoints': finalPoints,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });

      txn.set(txRef, {
        'uid': claim.uid,
        'sourceClaimId': claim.id,
        'category': isBreeding ? 'breederPoints' : 'plantPoints',
        'delta': finalPoints,
        'reason': 'Approved claim: ${claim.details['title'] ?? claim.subtype}',
        'createdBy': adminUid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final updatedAwards = _grantAwards(
        existingAwards: awardsList,
        isBreedingApproval: isBreeding,
        newBreederPoints: newBreeder,
        newPlantPoints: newPlant,
        newTotalPoints: newTotal,
      );

      txn.update(memberRef, {
        'breederPoints': newBreeder,
        'plantPoints': newPlant,
        'totalPoints': newTotal,
        'awards': updatedAwards,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  List<String> _grantAwards({
    required List<String> existingAwards,
    required bool isBreedingApproval,
    required int newBreederPoints,
    required int newPlantPoints,
    required int newTotalPoints,
  }) {
    final result = [...existingAwards];

    void grant(String id) {
      if (!result.contains(id)) result.add(id);
    }

    if (isBreedingApproval) {
      grant('first_breeding_approved');
    } else {
      grant('first_plant_approved');
    }

    if (newBreederPoints >= 100) grant('breeder_100');
    if (newPlantPoints >= 100) grant('plant_100');
    if (newTotalPoints >= 250) grant('overall_250');

    return result;
  }

  Future<void> seedDefaultAwards() async {
    for (final award in AppConfig.defaultAwards) {
      final id = award['id'] as String;
      await awards.doc(id).set({
        'name': award['name'],
        'description': award['description'],
        'type': award['type'],
        'threshold': award['threshold'],
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }
}
