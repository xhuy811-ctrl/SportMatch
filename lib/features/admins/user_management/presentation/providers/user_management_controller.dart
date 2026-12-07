import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/user_management/domain/entities/user_entity.dart';
import '../../domain/usecases/user_management_use_cases.dart';

class UserManagementController extends ChangeNotifier {
  static const _temporaryAdminUiPermissionBypass = true;

  UserManagementController(
    this._useCases, {
    required this.currentUserId,
    this.currentUserEmail,
    this.currentUserEmailVerified = false,
    this.superAdminEmail,
  });

  final UserManagementUseCases _useCases;
  final String? currentUserId;
  final String? currentUserEmail;
  final bool currentUserEmailVerified;
  final String? superAdminEmail;

  List<UserEntity> users = const [];
  List<RoleEntity> roles = const [];
  String? errorMessage;
  bool isLoading = true;
  bool canViewUsers = false;
  bool canUpdateUsers = false;
  bool canViewRoles = false;

  StreamSubscription<List<UserEntity>>? _usersSubscription;
  StreamSubscription<List<RoleEntity>>? _rolesSubscription;

  bool get canAccessAdministration => canViewUsers || canUpdateUsers;

  Future<void> load() async {
    if (currentUserId == null) {
      errorMessage = 'Sign in to open the user management page.';
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      if (_temporaryAdminUiPermissionBypass || _isSuperAdmin) {
        _setPermissions(PermissionEntity.ids);
        _watchData();
        return;
      }

      final profile = await _useCases.getUser(currentUserId!);
      if (profile == null || !profile.isActive) {
        errorMessage = 'This account does not have an active profile.';
        return;
      }

      final role = await _useCases.getRole(profile.roleId);
      if (role == null) return;

      _setPermissions(role.permissions);
      if (!canAccessAdministration) {
        errorMessage = 'You do not have permission to manage users.';
        return;
      }

      _watchData();
    } on FirebaseException catch (error) {
      errorMessage = error.message ?? 'Firebase error: ${error.code}';
    } on StateError catch (error) {
      errorMessage = error.message;
    } on FormatException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> assignUserRole(String uid, String roleId) async {
    if (!canUpdateUsers) {
      return _setError('You do not have permission to update users.');
    }
    if (!canViewRoles) {
      return _setError('You do not have permission to view roles.');
    }
    if (uid == currentUserId) {
      return _setError('You cannot change your own role.');
    }

    errorMessage = null;
    notifyListeners();
    try {
      await _useCases.assignUserRole(uid, roleId);
    } on FirebaseException catch (error) {
      _setError(error.message ?? 'Firebase error: ${error.code}');
    } on StateError catch (error) {
      _setError(error.message);
    }
  }

  void _setPermissions(Set<String> permissions) {
    canViewUsers = permissions.contains(PermissionIds.usersView);
    canUpdateUsers = permissions.contains(PermissionIds.usersUpdate);
    canViewRoles = permissions.contains(PermissionIds.rolesView);
  }

  void _watchData() {
    if (canViewUsers) {
      _usersSubscription = _useCases.watchUsers().listen((value) {
        users = value;
        notifyListeners();
      }, onError: _handleStreamError);
    }
    if (canViewRoles) {
      _rolesSubscription = _useCases.watchRoles().listen((value) {
        roles = value;
        notifyListeners();
      }, onError: _handleStreamError);
    }
  }

  bool get _isSuperAdmin {
    final configuredEmail = superAdminEmail?.trim().toLowerCase();
    return configuredEmail != null &&
        configuredEmail.isNotEmpty &&
        currentUserEmailVerified &&
        currentUserEmail?.trim().toLowerCase() == configuredEmail;
  }

  void _handleStreamError(Object error) => _setError(error.toString());

  void _setError(String message) {
    errorMessage = message;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_usersSubscription?.cancel());
    unawaited(_rolesSubscription?.cancel());
    super.dispose();
  }
}
