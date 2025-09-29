enum UserRole {
  customer('customer', 'Customer', 'Order food delivery'),
  rider('rider', 'Rider', 'Become a delivery partner'),
  merchant('merchant', 'Merchant', 'Partner with us'),
  shareholder('shareholder', 'Shareholder', 'Platform investor'),
  businessHub('businessHub', 'Business Hub', 'Municipality/City management'),
  loadingStation('loadingStation', 'Loading Station', 'Area coordination'),
  admin('admin', 'Admin', 'System administration');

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
      case 'shareholder':
        return UserRole.shareholder;
      case 'businesshub':
      case 'business_hub':
        return UserRole.businessHub;
      case 'loadingstation':
      case 'loading_station':
        return UserRole.loadingStation;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.customer;
    }
  }

  /// Check if role has mobile app interface
  bool get hasMobileApp {
    return this != UserRole.admin;
  }

  /// Check if role has web dashboard interface
  bool get hasWebDashboard {
    return this == UserRole.admin;
  }

  /// Get role-specific accent color
  String get accentColorName {
    switch (this) {
      case UserRole.customer:
        return 'customerAccent';
      case UserRole.rider:
        return 'riderAccent';
      case UserRole.merchant:
        return 'merchantAccent';
      case UserRole.shareholder:
        return 'shareholderAccent';
      case UserRole.businessHub:
        return 'businessHubAccent';
      case UserRole.loadingStation:
        return 'loadingStationAccent';
      case UserRole.admin:
        return 'adminAccent';
    }
  }
}