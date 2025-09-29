enum UserRole {
  customer('customer', 'Customer', 'Order food delivery'),
  rider('rider', 'Rider', 'Become a delivery partner'),
  merchant('merchant', 'Merchant', 'Partner with us');

  const UserRole(this.id, this.displayName, this.description);

  final String id;
  final String displayName;
  final String description;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'customer':
        return UserRole.customer;
      case 'rider':
        return UserRole.rider;
      case 'merchant':
        return UserRole.merchant;
      default:
        return UserRole.customer;
    }
  }
}