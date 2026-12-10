enum AppRole {
  admin,
  player,
  host;

  static AppRole? tryParse(Object? value) {
    if (value is! String) return null;

    for (final role in AppRole.values) {
      if (role.name == value) return role;
    }
    return null;
  }
}
