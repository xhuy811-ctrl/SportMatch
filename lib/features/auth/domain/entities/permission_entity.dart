import 'package:equatable/equatable.dart';

class PermissionIds {
  static const viewMatches = 'matches.view';
  static const createMatches = 'matches.create';
  static const findOpponents = 'opponents.find';
  static const bookCourts = 'courts.book';
  static const viewMatchHistory = 'match_history.view';
  static const viewLeaderboard = 'leaderboard.view';
  static const manageCourts = 'courts.manage';
  static const manageBookings = 'bookings.manage';
  static const manageUsers = 'users.manage';
  static const manageRoles = 'roles.manage';
  static const syncPermissions = 'permissions.sync';
}

class PermissionEntity extends Equatable {
  final String id;
  final String name;
  final String description;

  const PermissionEntity({
    required this.id,
    required this.name,
    required this.description,
  });

  static const catalog = <PermissionEntity>[
    PermissionEntity(
      id: PermissionIds.viewMatches,
      name: 'Xem trận đấu',
      description: 'Xem các trận đấu trong hệ thống.',
    ),
    PermissionEntity(
      id: PermissionIds.createMatches,
      name: 'Tạo trận đấu',
      description: 'Tạo và quản lý trận đấu của mình.',
    ),
    PermissionEntity(
      id: PermissionIds.findOpponents,
      name: 'Tìm đối thủ',
      description: 'Tìm người chơi và trận đấu phù hợp.',
    ),
    PermissionEntity(
      id: PermissionIds.bookCourts,
      name: 'Đặt sân',
      description: 'Đặt sân thể thao.',
    ),
    PermissionEntity(
      id: PermissionIds.viewMatchHistory,
      name: 'Xem lịch sử trận đấu',
      description: 'Xem lịch sử trận đấu của mình.',
    ),
    PermissionEntity(
      id: PermissionIds.viewLeaderboard,
      name: 'Xem bảng xếp hạng',
      description: 'Xem bảng xếp hạng người chơi.',
    ),
    PermissionEntity(
      id: PermissionIds.manageCourts,
      name: 'Quản lý sân',
      description: 'Tạo, cập nhật và quản lý sân thể thao.',
    ),
    PermissionEntity(
      id: PermissionIds.manageBookings,
      name: 'Quản lý đặt sân',
      description: 'Quản lý lịch đặt sân.',
    ),
    PermissionEntity(
      id: PermissionIds.manageUsers,
      name: 'Quản lý người dùng',
      description: 'Xem người dùng và gán vai trò.',
    ),
    PermissionEntity(
      id: PermissionIds.manageRoles,
      name: 'Quản lý vai trò',
      description: 'Tạo và quản lý vai trò.',
    ),
    PermissionEntity(
      id: PermissionIds.syncPermissions,
      name: 'Đồng bộ quyền',
      description: 'Đồng bộ danh mục quyền cố định lên Firestore.',
    ),
  ];

  static Set<String> get ids =>
      catalog.map((permission) => permission.id).toSet();

  @override
  List<Object?> get props => [id, name, description];
}
