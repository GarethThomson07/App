import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_service.dart';
import 'firestore_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService.instance);
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService.instance);
