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
      PermissionIds.viewMatches,
      PermissionIds.createMatches,
      PermissionIds.findOpponents,
      PermissionIds.bookCourts,
      PermissionIds.viewMatchHistory,
      PermissionIds.viewLeaderboard,
    },
    isSystem: true,
  );

  static const host = RoleEntity(
    id: 'host',
    name: 'Chủ sân',
    description: 'Quản lý sân và lịch đặt sân.',
    permissionIds: {
      PermissionIds.viewMatches,
      PermissionIds.manageCourts,
      PermissionIds.manageBookings,
    },
    isSystem: true,
  );

  static const admin = RoleEntity(
    id: 'admin',
    name: 'Quản trị viên',
    description: 'Quản lý toàn bộ chức năng hệ thống.',
    permissionIds: {
      PermissionIds.viewMatches,
      PermissionIds.createMatches,
      PermissionIds.findOpponents,
      PermissionIds.bookCourts,
      PermissionIds.viewMatchHistory,
      PermissionIds.viewLeaderboard,
      PermissionIds.manageCourts,
      PermissionIds.manageBookings,
      PermissionIds.manageUsers,
      PermissionIds.manageRoles,
      PermissionIds.syncPermissions,
    },
    isSystem: true,
  );

  static const systemRoles = [player, host, admin];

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
