class AppConstants {
  // App Info
  static const String appName = 'LAGONA Business Hub';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Territory Management & Operations';

  // Business Logic Constants
  
  // Commission Rates (as per LAGONA business model)
  static const double businessHubCommissionRate = 0.50; // 50%
  static const double loadingStationCommissionRate = 0.20; // 20%
  static const double riderCommissionRate = 0.18; // 18%
  static const double platformCommissionRate = 0.12; // 12%

  // Top-up Bonus Rates
  static const double businessHubTopupBonus = 0.50; // 50% bonus
  static const double loadingStationTopupBonusMin = 0.20; // 20% minimum
  static const double loadingStationTopupBonusMax = 0.30; // 30% maximum

  // Delivery Pricing
  static const double baseDeliveryFee = 65.0; // ₱65
  static const double perKilometerRate = 10.0; // ₱10/km

  // Business Hierarchy
  static const int maxLoadingStationsPerBusinessHub = 50;
  static const int maxRidersPerLoadingStation = 25;
  static const int maxMerchantsPerBusinessHub = 500;

  // Territory Management
  static const double defaultTerritoryRadiusKm = 10.0;
  static const double maxTerritoryRadiusKm = 50.0;
  static const double minTerritoryRadiusKm = 1.0;

  // QR Code Configuration
  static const String bhCodePrefix = 'BHCODE';
  static const String lsCodePrefix = 'LSCODE';
  static const String rCodePrefix = 'RCODE';
  static const int codeExpirationDays = 30;

  // Validation Constants
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minBusinessNameLength = 3;
  static const int maxBusinessNameLength = 100;
  static const int phoneNumberLength = 11;

  // File Upload Limits
  static const int maxImageSizeMB = 10;
  static const int maxDocumentSizeMB = 20;
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> allowedDocumentFormats = ['pdf', 'doc', 'docx'];

  // Notification Types
  static const String notificationNewMerchant = 'new_merchant';
  static const String notificationCommissionReceived = 'commission_received';
  static const String notificationTopupCompleted = 'topup_completed';
  static const String notificationLoadingStationCreated = 'loading_station_created';
  static const String notificationTerritoryUpdate = 'territory_update';

  // API Timeouts
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 60;

  // Google Maps API Key (should be moved to environment variables in production)
  static const String googleMapsApiKey = 'AIzaSyCxDy_j6d_ihjneRAXhWvASUGcnt7tfSDw';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Map Configuration
  static const double defaultMapZoom = 14.0;
  static const double minMapZoom = 10.0;
  static const double maxMapZoom = 20.0;

  // Chart Configuration
  static const int maxChartDataPoints = 30;
  static const int defaultChartDays = 7;

  // Cache Duration
  static const int cacheDurationMinutes = 30;
  static const int longCacheDurationHours = 24;

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // Splash Screen Durations
  static const Duration splashMinimumDuration = Duration(milliseconds: 2000);
  static const Duration splashAuthTimeout = Duration(seconds: 5);
  static const Duration splashCheckInterval = Duration(milliseconds: 200);
  static const Duration splashNavigationTransition = Duration(milliseconds: 800);

  // Local Storage Keys
  static const String keyUserToken = 'user_token';
  static const String keyUserRole = 'user_role';
  static const String keyBusinessHubId = 'business_hub_id';
  static const String keyTerritoryBounds = 'territory_bounds';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyDarkModeEnabled = 'dark_mode_enabled';
  static const String keyLanguageCode = 'language_code';

  // Error Messages
  static const String errorNetworkConnection = 'No internet connection. Please check your network settings.';
  static const String errorServerTimeout = 'Server timeout. Please try again later.';
  static const String errorUnauthorized = 'Session expired. Please login again.';
  static const String errorInvalidCredentials = 'Invalid username or password.';
  static const String errorPermissionDenied = 'You do not have permission to perform this action.';
  static const String errorLocationPermission = 'Location permission is required for territory management.';
  static const String errorCameraPermission = 'Camera permission is required for document upload.';

  // Success Messages
  static const String successLoginComplete = 'Welcome to LAGONA Business Hub!';
  static const String successLoadingStationCreated = 'Loading Station created successfully.';
  static const String successMerchantApproved = 'Merchant approved successfully.';
  static const String successTopupCompleted = 'Top-up completed successfully.';
  static const String successProfileUpdated = 'Profile updated successfully.';

  // Status Values
  static const String statusActive = 'active';
  static const String statusInactive = 'inactive';
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';
  static const String statusSuspended = 'suspended';

  // Role Values
  static const String roleBusinessHub = 'business_hub';
  static const String roleLoadingStation = 'loading_station';
  static const String roleRider = 'rider';
  static const String roleMerchant = 'merchant';
  static const String roleCustomer = 'customer';
  static const String roleAdmin = 'admin';
  static const String roleShareholder = 'shareholder';

  // Date Formats
  static const String dateFormatDisplay = 'MMM dd, yyyy';
  static const String dateFormatAPI = 'yyyy-MM-dd';
  static const String dateTimeFormatDisplay = 'MMM dd, yyyy hh:mm a';
  static const String timeFormatDisplay = 'hh:mm a';

  // Currency
  static const String currencySymbol = '₱';
  static const String currencyCode = 'PHP';

  // Feature Flags (for future use)
  static const bool featureQRScanning = true;
  static const bool featureLocationTracking = true;
  static const bool featurePushNotifications = true;
  static const bool featureOfflineMode = true;
  static const bool featureBiometricAuth = false; // Future feature

  // Business Hub Specific
  static const List<String> requiredDocuments = [
    'Business Registration',
    'DTI Certificate',
    'Mayor\'s Permit',
    'Valid Government ID',
  ];

  static const List<String> merchantStatusOptions = [
    statusPending,
    statusApproved,
    statusRejected,
    statusSuspended,
  ];

  static const List<String> loadingStationStatusOptions = [
    statusActive,
    statusInactive,
    statusSuspended,
  ];

  // Sample Data (for development/testing)
  static const Map<String, double> sampleCommissionData = {
    'Jan': 12500.0,
    'Feb': 15800.0,
    'Mar': 18200.0,
    'Apr': 16700.0,
    'May': 19500.0,
    'Jun': 22100.0,
  };

  static const List<String> sampleMerchantTypes = [
    'Restaurant',
    'Fast Food',
    'Grocery Store',
    'Convenience Store',
    'Bakery',
    'Coffee Shop',
    'Pharmacy',
    'Other',
  ];
}

// Environment specific constants
class EnvironmentConstants {
  static const bool isDevelopment = true; // Change for production
  static const bool isDebugMode = true; // Change for production
  
  // Supabase Configuration - Real LAGONA Database
  static const String supabaseUrl = 'https://qmidomqyanvdfdlbucqg.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFtaWRvbXF5YW52ZGZkbGJ1Y3FnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1NzE5NzEsImV4cCI6MjA3MjE0Nzk3MX0.3V4Nw1zl1gtUYHVTfC4S6EQ_17KdaohizBRN4bMODNo';
  
  // API Base URLs
  static const String apiBaseUrl = supabaseUrl;
  static const String storageBaseUrl = '$supabaseUrl/storage/v1';
}