import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../auth/domain/entities/permission_entity.dart';
import '../../../../auth/domain/entities/role_entity.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../domain/usecases/admin_management_use_cases.dart';

class AdminManagementController extends ChangeNotifier {
  static const _temporaryAdminUiPermissionBypass = true;

  final AdminManagementUseCases _useCases;
  final String? currentUserId;
  final String? currentUserEmail;
  final bool currentUserEmailVerified;
  final String? superAdminEmail;

  AdminManagementController(
    this._useCases, {
    required this.currentUserId,
    this.currentUserEmail,
    this.currentUserEmailVerified = false,
    this.superAdminEmail,
  });

  List<UserEntity> users = const [];
  List<RoleEntity> roles = const [];
  String? errorMessage;
  bool isLoading = true;
  bool canViewUsers = false;
  bool canUpdateUsers = false;
  bool canViewRoles = false;
  bool canCreateRoles = false;
  bool canUpdateRoles = false;
  bool canDeleteRoles = false;
  bool canSyncPermissions = false;

  StreamSubscription<List<UserEntity>>? _usersSubscription;
  StreamSubscription<List<RoleEntity>>? _rolesSubscription;

  Future<void> load() async {
    if (currentUserId == null) {
      errorMessage = 'Vui lòng đăng nhập để mở trang quản trị.';
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      if (_temporaryAdminUiPermissionBypass) {
        _setPermissions(PermissionEntity.ids);
        _watchAdminData();
        return;
      }

      if (_isSuperAdmin) {
        _setPermissions(PermissionEntity.ids);
        _watchAdminData();
        return;
      }

      final profile = await _useCases.getUser(currentUserId!);
      if (profile == null || !profile.isActive) {
        errorMessage = 'Tài khoản chưa có hồ sơ hợp lệ hoặc đã bị vô hiệu hóa.';
        return;
      }

      final role = await _useCases.getRole(profile.roleId);
      if (role == null) {
        // Keep the role-missing detail out of the UI while role data is being
        // initialized; the page will show its standard no-permission state.
        return;
      }

      _setPermissions(role.permissionIds);
      if (!canAccessAdministration) {
        errorMessage = 'Tài khoản không có quyền truy cập trang quản trị.';
        return;
      }

      _watchAdminData();
    } on FirebaseException catch (error) {
      errorMessage = _firebaseErrorMessage(error);
    } on StateError catch (error) {
      errorMessage = error.message;
    } on FormatException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool get canManageUsers => canViewUsers || canUpdateUsers;

  bool get canManageRoles => canAccessRoles;

  bool get canAccessAdministration =>
      canViewUsers ||
      canUpdateUsers ||
      canAccessRoles ||
      canSyncPermissions;

  bool get canAccessRoles =>
      canViewRoles ||
      canCreateRoles ||
      canUpdateRoles ||
      canDeleteRoles;

  Future<void> assignUserRole(String uid, String roleId) async {
    if (!canUpdateUsers) {
      return _setError('Bạn không có quyền cập nhật người dùng.');
    }
    if (!canViewRoles) {
      return _setError('Bạn không có quyền xem danh sách vai trò.');
    }
    if (uid == currentUserId) {
      return _setError(
        'Không thể tự thay đổi vai trò của tài khoản đang đăng nhập.',
      );
    }
    await _runAction(() => _useCases.assignUserRole(uid, roleId));
  }

  Future<void> saveRole(RoleEntity role) async {
    if (role.isSystem ||
        RoleEntity.systemRoles.any((item) => item.id == role.id)) {
      return _setError('Không thể chỉnh sửa vai trò hệ thống.');
    }
    if (role.id.isEmpty && !canCreateRoles) {
      return _setError('Bạn không có quyền quản lý vai trò: không thể tạo vai trò.');
    }
    if (role.id.isNotEmpty && !canUpdateRoles) {
      return _setError('Bạn không có quyền cập nhật vai trò.');
    }
    if (role.name.trim().isEmpty) {
      return _setError('Vui lòng nhập tên vai trò.');
    }
    if (!PermissionEntity.ids.containsAll(role.permissionIds)) {
      return _setError('Vai trò chứa quyền không có trong danh mục.');
    }
    await _runAction(() async {
      await _useCases.saveRole(role);
    });
  }

  Future<void> deleteRole(String roleId) async {
    if (!canDeleteRoles) {
      return _setError('Bạn không có quyền xóa vai trò.');
    }
    if (RoleEntity.systemRoles.any((item) => item.id == roleId)) {
      return _setError('Không thể xóa vai trò hệ thống.');
    }
    await _runAction(() => _useCases.deleteRole(roleId));
  }

  Future<void> syncAuthorizationCatalog() async {
    if (!canSyncPermissions) {
      return _setError('Bạn không có quyền đồng bộ danh mục quyền.');
    }
    await _runAction(_useCases.syncAuthorizationCatalog);
  }

  Future<void> _runAction(Future<void> Function() action) async {
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } on FirebaseException catch (error) {
      _setError(_firebaseErrorMessage(error));
    } on StateError catch (error) {
      _setError(error.message);
    }
  }

  void _handleStreamError(Object error) {
    _setError(error.toString());
  }

  String _firebaseErrorMessage(FirebaseException error) =>
      error.message ?? 'Lỗi Firebase: ${error.code}';

  void _setPermissions(Set<String> permissions) {
    canViewUsers = permissions.contains(PermissionIds.usersView);
    canUpdateUsers = permissions.contains(PermissionIds.usersUpdate);
    canViewRoles = permissions.contains(PermissionIds.rolesView);
    canCreateRoles = permissions.contains(PermissionIds.rolesCreate);
    canUpdateRoles = permissions.contains(PermissionIds.rolesUpdate);
    canDeleteRoles = permissions.contains(PermissionIds.rolesDelete);
    canSyncPermissions =
        permissions.contains(PermissionIds.permissionsCreate) &&
        permissions.contains(PermissionIds.permissionsUpdate);
  }

  bool get _isSuperAdmin {
    final configuredEmail = superAdminEmail?.trim().toLowerCase();
    return configuredEmail != null &&
        configuredEmail.isNotEmpty &&
        currentUserEmailVerified &&
        currentUserEmail?.trim().toLowerCase() == configuredEmail;
  }

  void _watchAdminData() {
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
