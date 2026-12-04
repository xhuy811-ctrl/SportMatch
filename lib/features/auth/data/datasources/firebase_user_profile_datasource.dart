import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../models/user_model.dart';

class FirebaseUserProfileDatasource {
  final FirebaseFirestore _firestore;

  FirebaseUserProfileDatasource(this._firestore);

  Future<String> ensureProfile(firebase_auth.User user) async {
    final profile = _firestore.collection('users').doc(user.uid);
    final snapshot = await profile.get();

    if (snapshot.exists) {
      final roleId = snapshot.data()?['roleId'];
      return roleId is String && roleId.isNotEmpty ? roleId : 'player';
    }

    const roleId = 'player';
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
}
