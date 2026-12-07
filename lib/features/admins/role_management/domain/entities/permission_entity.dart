import 'package:equatable/equatable.dart';

enum PermissionAction { view, create, update, delete }

class PermissionResource extends Equatable {
  final String id;
  final String name;

  const PermissionResource({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class PermissionIds {
  static const matchesView = 'matches.view';
  static const matchesCreate = 'matches.create';
  static const matchesUpdate = 'matches.update';
  static const matchesDelete = 'matches.delete';

  static const opponentsView = 'opponents.view';
  static const opponentsCreate = 'opponents.create';
  static const opponentsUpdate = 'opponents.update';
  static const opponentsDelete = 'opponents.delete';

  static const courtsView = 'courts.view';
  static const courtsCreate = 'courts.create';
  static const courtsUpdate = 'courts.update';
  static const courtsDelete = 'courts.delete';

  static const bookingsView = 'bookings.view';
  static const bookingsCreate = 'bookings.create';
  static const bookingsUpdate = 'bookings.update';
  static const bookingsDelete = 'bookings.delete';

  static const matchHistoryView = 'match_history.view';
  static const matchHistoryCreate = 'match_history.create';
  static const matchHistoryUpdate = 'match_history.update';
  static const matchHistoryDelete = 'match_history.delete';

  static const leaderboardView = 'leaderboard.view';
  static const leaderboardCreate = 'leaderboard.create';
  static const leaderboardUpdate = 'leaderboard.update';
  static const leaderboardDelete = 'leaderboard.delete';

  static const usersView = 'users.view';
  static const usersCreate = 'users.create';
  static const usersUpdate = 'users.update';
  static const usersDelete = 'users.delete';

  static const rolesView = 'roles.view';
  static const rolesCreate = 'roles.create';
  static const rolesUpdate = 'roles.update';
  static const rolesDelete = 'roles.delete';

  static const permissionsView = 'permissions.view';
  static const permissionsCreate = 'permissions.create';
  static const permissionsUpdate = 'permissions.update';
  static const permissionsDelete = 'permissions.delete';

  static const legacyUsersManage = 'users.manage';
  static const legacyRolesManage = 'roles.manage';
  static const legacyCourtsManage = 'courts.manage';
  static const legacyBookingsManage = 'bookings.manage';
  static const legacyPermissionsSync = 'permissions.sync';
  static const legacyFindOpponents = 'opponents.find';
  static const legacyBookCourts = 'courts.book';

  static const legacyAliases = <String, Set<String>>{
    legacyUsersManage: {
      usersView,
      usersCreate,
      usersUpdate,
      usersDelete,
    },
    legacyRolesManage: {
      rolesView,
      rolesCreate,
      rolesUpdate,
      rolesDelete,
    },
    legacyCourtsManage: {
      courtsView,
      courtsCreate,
      courtsUpdate,
      courtsDelete,
    },
    legacyBookingsManage: {
      bookingsView,
      bookingsCreate,
      bookingsUpdate,
      bookingsDelete,
    },
    legacyPermissionsSync: {permissionsCreate, permissionsUpdate},
    legacyFindOpponents: {opponentsView},
    legacyBookCourts: {bookingsCreate},
  };

  static Set<String> normalize(Iterable<String> ids) {
    final normalized = <String>{};
    for (final id in ids) {
      if (PermissionEntity.ids.contains(id)) {
        normalized.add(id);
      } else {
        normalized.addAll(legacyAliases[id] ?? const {});
      }
    }
    return Set.unmodifiable(normalized);
  }
}

class PermissionEntity extends Equatable {
  final String id;
  final String resourceId;
  final PermissionAction action;
  final String name;
  final String description;

  const PermissionEntity({
    required this.id,
    required this.resourceId,
    required this.action,
    required this.name,
    required this.description,
  });

  static const resources = <PermissionResource>[
    PermissionResource(id: 'matches', name: 'trận đấu'),
    PermissionResource(id: 'opponents', name: 'đối thủ'),
    PermissionResource(id: 'courts', name: 'sân'),
    PermissionResource(id: 'bookings', name: 'lịch đặt sân'),
    PermissionResource(id: 'match_history', name: 'lịch sử trận đấu'),
    PermissionResource(id: 'leaderboard', name: 'bảng xếp hạng'),
    PermissionResource(id: 'users', name: 'người dùng'),
    PermissionResource(id: 'roles', name: 'vai trò'),
    PermissionResource(id: 'permissions', name: 'quyền'),
  ];

  static final List<PermissionEntity> catalog = List.unmodifiable([
    for (final resource in resources)
      for (final action in PermissionAction.values)
        PermissionEntity(
          id: '${resource.id}.${action.name}',
          resourceId: resource.id,
          action: action,
          name: '${_actionName(action)} ${resource.name}',
          description:
              'Cho phép ${_actionPhrase(action)} ${resource.name} trong hệ thống.',
        ),
  ]);

  static final Set<String> ids = Set.unmodifiable(
    catalog.map((permission) => permission.id),
  );

  static String _actionName(PermissionAction action) => switch (action) {
    PermissionAction.view => 'Xem',
    PermissionAction.create => 'Tạo',
    PermissionAction.update => 'Cập nhật',
    PermissionAction.delete => 'Xóa',
  };

  static String _actionPhrase(PermissionAction action) => switch (action) {
    PermissionAction.view => 'xem',
    PermissionAction.create => 'tạo',
    PermissionAction.update => 'cập nhật',
    PermissionAction.delete => 'xóa',
  };

  @override
  List<Object?> get props => [
    id,
    resourceId,
    action,
    name,
    description,
  ];
}
