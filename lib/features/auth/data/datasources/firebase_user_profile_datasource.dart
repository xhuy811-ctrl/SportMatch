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

  Future<String> ensureProfile(firebase_auth.User user) async {
    final profile = _firestore.collection('users').doc(user.uid);
    final snapshot = await profile.get();
    final isSuperAdmin = _matchesSuperAdminEmail(user);

    if (snapshot.exists) {
      if (isSuperAdmin && snapshot.data()?['roleId'] != 'admin') {
        await profile.update({
          'roleId': 'admin',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return 'admin';
      }
      final roleId = snapshot.data()?['roleId'];
      return roleId is String && roleId.isNotEmpty ? roleId : 'player';
    }

    final roleId = isSuperAdmin ? 'admin' : 'player';
    await profile.set(
      UserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        phoneNumber: user.phoneNumber,
        roleId: roleId,
        emailVerified: user.emailVerified,
        createdAt: user.metadata.creationTime,
      ).toFirestore(),
    );
    return roleId;
  }

  bool _matchesSuperAdminEmail(firebase_auth.User user) {
    final configuredEmail = superAdminEmail?.trim().toLowerCase();
    return configuredEmail != null &&
        configuredEmail.isNotEmpty &&
        user.emailVerified &&
        user.email?.trim().toLowerCase() == configuredEmail;
  }
}
