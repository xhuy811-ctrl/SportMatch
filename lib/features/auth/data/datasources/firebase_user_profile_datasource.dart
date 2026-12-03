import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../models/user_model.dart';

class FirebaseUserProfileDatasource {
  final FirebaseFirestore _firestore;
  final String? superAdminEmail;

  FirebaseUserProfileDatasource(
    this._firestore, {
    required this.superAdminEmail,
  });

  Future<void> ensureProfile(firebase_auth.User user) async {
    final profile = _firestore.collection('users').doc(user.uid);
    final snapshot = await profile.get();
    final isSuperAdmin = _matchesSuperAdminEmail(user.email);

    if (snapshot.exists) {
      if (isSuperAdmin && snapshot.data()?['roleId'] != 'admin') {
        await profile.update({
          'roleId': 'admin',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return;
    }

    await profile.set(
      UserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        phoneNumber: user.phoneNumber,
        roleId: isSuperAdmin ? 'admin' : 'player',
        emailVerified: user.emailVerified,
        createdAt: user.metadata.creationTime,
      ).toFirestore(),
    );
  }

  bool _matchesSuperAdminEmail(String? email) {
    final configuredEmail = superAdminEmail?.trim().toLowerCase();
    return configuredEmail != null &&
        configuredEmail.isNotEmpty &&
        email?.trim().toLowerCase() == configuredEmail;
  }
}
