import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class CurrentUserRoleProvider extends ChangeNotifier {
  final FirebaseFirestore? _firestore;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _profileSubscription;

  String? roleId;
  String? errorMessage;
  bool isLoading = false;

  CurrentUserRoleProvider(this._firestore, {required FirebaseAuth auth}) {
    isLoading = true;
    _authSubscription = auth.authStateChanges().listen(
      _handleAuthState,
      onError: _handleError,
    );
  }

  CurrentUserRoleProvider.forTesting({this.roleId}) : _firestore = null;

  void _handleAuthState(User? user) {
    unawaited(_profileSubscription?.cancel());
    errorMessage = null;

    if (user == null) {
      roleId = 'player';
      isLoading = false;
      notifyListeners();
      return;
    }

    roleId = null;
    isLoading = true;
    notifyListeners();
    _profileSubscription = _firestore!
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(_handleProfile, onError: _handleError);
  }

  void _handleProfile(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    if (!snapshot.exists) {
      roleId = null;
      errorMessage = 'Không tìm thấy hồ sơ vai trò của tài khoản.';
    } else if (snapshot.data()?['isActive'] != true) {
      roleId = null;
      errorMessage = 'Tài khoản đã bị vô hiệu hóa.';
    } else {
      final storedRoleId = snapshot.data()?['roleId'];
      if (storedRoleId is String && storedRoleId.isNotEmpty) {
        roleId = storedRoleId;
        errorMessage = null;
      } else {
        roleId = null;
        errorMessage = 'Hồ sơ tài khoản chưa có vai trò hợp lệ.';
      }
    }

    isLoading = false;
    notifyListeners();
  }

  void _handleError(Object error) {
    roleId = null;
    errorMessage = error.toString();
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    unawaited(_profileSubscription?.cancel());
    super.dispose();
  }
}
