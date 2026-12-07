import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:sportmatch/features/admins/role_management/domain/entities/permission_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/entities/role_entity.dart';
import 'package:sportmatch/features/admins/role_management/domain/usecases/role_management_use_cases.dart';
class RoleManagementController extends ChangeNotifier {
  static const _temporaryAdminUiPermissionBypass = true;

  RoleManagementController(
    this._useCases, {
    required this.currentUserId,
    this.currentUserEmail,
    this.currentUserEmailVerified = false,
    this.superAdminEmail,
  });

  final RoleManagementUseCases _useCases;
  final String? currentUserId;
  final String? currentUserEmail;
  final bool currentUserEmailVerified;
  final String? superAdminEmail;

  List<RoleEntity> roles = const [];
  String? errorMessage;
  bool isLoading = true;
  bool canViewRoles = false;
  bool canCreateRoles = false;
  bool canUpdateRoles = false;
  bool canDeleteRoles = false;

  StreamSubscription<List<RoleEntity>>? _rolesSubscription;

  bool get canAccessRoles =>
      canViewRoles || canCreateRoles || canUpdateRoles || canDeleteRoles;

  Future<void> load() async {
    if (currentUserId == null) {
      errorMessage = 'Sign in to open the role management page.';
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      if (_temporaryAdminUiPermissionBypass || _isSuperAdmin) {
        _setPermissions(PermissionEntity.ids);
        _watchRoles();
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
      if (!canAccessRoles) {
        errorMessage = 'You do not have permission to manage roles.';
        return;
      }

      _watchRoles();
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

  Future<void> saveRole(RoleEntity role) async {
    if (role.isSystem ||
        RoleEntity.systemRoles.any((item) => item.id == role.id)) {
      return _setError('You cannot edit system roles.');
    }
    if (role.id.isEmpty && !canCreateRoles) {
      return _setError('You do not have permission to create roles.');
    }
    if (role.id.isNotEmpty && !canUpdateRoles) {
      return _setError('You do not have permission to update roles.');
    }
    if (role.name.trim().isEmpty) {
      return _setError('Enter a role name.');
    }
    if (!PermissionEntity.ids.containsAll(role.permissions)) {
      return _setError('The role contains an unknown permission.');
    }

    await _runAction(() async {
      await _useCases.saveRole(role);
    });
  }

  Future<void> deleteRole(String roleId) async {
    if (!canDeleteRoles) {
      return _setError('You do not have permission to delete roles.');
    }
    if (RoleEntity.systemRoles.any((item) => item.id == roleId)) {
      return _setError('You cannot delete system roles.');
    }

    await _runAction(() => _useCases.deleteRole(roleId));
  }

  void _setPermissions(Set<String> permissions) {
    canViewRoles = permissions.contains(PermissionIds.rolesView);
    canCreateRoles = permissions.contains(PermissionIds.rolesCreate);
    canUpdateRoles = permissions.contains(PermissionIds.rolesUpdate);
    canDeleteRoles = permissions.contains(PermissionIds.rolesDelete);
  }

  void _watchRoles() {
    if (canViewRoles) {
      _rolesSubscription = _useCases.watchRoles().listen((value) {
        roles = value;
        notifyListeners();
      }, onError: (Object error) => _setError(error.toString()));
    }
  }

  bool get _isSuperAdmin {
    final configuredEmail = superAdminEmail?.trim().toLowerCase();
    return configuredEmail != null &&
        configuredEmail.isNotEmpty &&
        currentUserEmailVerified &&
        currentUserEmail?.trim().toLowerCase() == configuredEmail;
  }

  Future<void> _runAction(Future<void> Function() action) async {
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } on FirebaseException catch (error) {
      _setError(error.message ?? 'Firebase error: ${error.code}');
    } on StateError catch (error) {
      _setError(error.message);
    }
  }

  void _setError(String message) {
    errorMessage = message;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_rolesSubscription?.cancel());
    super.dispose();
  }
}
