enum UserRole {
  user(1, 'User'),
  moderator(2, 'Moderator'),
  superAdmin(3, 'Super Admin');

  final int level;
  final String displayName;
  const UserRole(this.level, this.displayName);

  bool get isModeratorOrHigher => level >= 2;
  bool get isSuperAdmin => level >= 3;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'moderator':
        return UserRole.moderator;
      case 'super_admin':
        return UserRole.superAdmin;
      default:
        return UserRole.user;
    }
  }
}
