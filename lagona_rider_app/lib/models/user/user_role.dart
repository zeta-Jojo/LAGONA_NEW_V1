enum UserRole {
  rider('rider', 'Rider', 'Delivery Partner');

  const UserRole(this.id, this.displayName, this.description);

  final String id;
  final String displayName;
  final String description;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'rider':
        return UserRole.rider;
      default:
        return UserRole.rider;
    }
  }
}