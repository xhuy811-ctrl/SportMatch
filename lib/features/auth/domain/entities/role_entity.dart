import 'package:equatable/equatable.dart';

import 'permission_entity.dart';

class RoleEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final Set<String> permissionIds;
  final bool isSystem;
  final DateTime? createdAt;

  const RoleEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.permissionIds,
    this.isSystem = false,
    this.createdAt,
  });

  bool hasPermission(String permissionId) =>
      permissionIds.contains(permissionId);

  static const player = RoleEntity(
    id: 'player',
    name: 'Người chơi',
    description: 'Vai trò mặc định dành cho người chơi.',
    permissionIds: {
      PermissionIds.matchesView,
      PermissionIds.matchesCreate,
      PermissionIds.opponentsView,
      PermissionIds.courtsView,
      PermissionIds.bookingsView,
      PermissionIds.bookingsCreate,
      PermissionIds.matchHistoryView,
      PermissionIds.leaderboardView,
    },
    isSystem: true,
  );

  static const host = RoleEntity(
    id: 'host',
    name: 'Chủ sân',
    description: 'Quản lý sân và lịch đặt sân.',
    permissionIds: {
      PermissionIds.matchesView,
      PermissionIds.courtsView,
      PermissionIds.courtsCreate,
      PermissionIds.courtsUpdate,
      PermissionIds.courtsDelete,
      PermissionIds.bookingsView,
      PermissionIds.bookingsCreate,
      PermissionIds.bookingsUpdate,
      PermissionIds.bookingsDelete,
    },
    isSystem: true,
  );

  static final admin = RoleEntity(
    id: 'admin',
    name: 'Quản trị viên',
    description: 'Quản lý toàn bộ chức năng hệ thống.',
    permissionIds: PermissionEntity.ids,
    isSystem: true,
  );

  static final systemRoles = [player, host, admin];

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    permissionIds,
    isSystem,
    createdAt,
  ];
}
