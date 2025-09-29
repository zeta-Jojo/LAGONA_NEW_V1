import '../../models/user/user_model.dart';
import '../../models/user/user_role.dart';

class MockAuthService {
  // Mock riders for testing
  static final List<UserModel> _mockRiders = [
    // Active Rider
    UserModel(
      id: '1',
      email: 'rider1@lagona.com',
      fullName: 'Maria Santos',
      phoneNumber: '09123456789',
      role: UserRole.rider,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isVerified: true,
      lscode: 'CC001-LH01',
      rcode: 'R-CC001-LH01-001',
      isOnline: true,
      currentLatitude: 10.3157,
      currentLongitude: 123.8854,
    ),
    
    // Online Rider (changed from offline for demo)
    UserModel(
      id: '2',
      email: 'rider2@lagona.com',
      fullName: 'Juan Dela Cruz',
      phoneNumber: '09987654321',
      role: UserRole.rider,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      isVerified: true,
      lscode: 'CC001-IT02',
      rcode: 'R-CC001-IT02-002',
      isOnline: true,
      currentLatitude: 10.3215,
      currentLongitude: 123.9065,
    ),
    
    // New Rider (online for demo)
    UserModel(
      id: '3',
      email: 'rider3@lagona.com',
      fullName: 'Ana Rodriguez',
      phoneNumber: '09555444333',
      role: UserRole.rider,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isVerified: false,
      lscode: 'CC002-BT01',
      rcode: 'R-CC002-BT01-003',
      isOnline: true,
    ),
  ];

  // Mock login with delay to simulate network call
  static Future<UserModel?> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // For demo purposes, any password works
    final user = _mockRiders.firstWhere(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
      orElse: () => throw Exception('User not found'),
    );
    
    return user;
  }

  // Mock registration for riders
  static Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String lscode,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 3));
    
    // Check if user already exists
    final existingUser = _mockRiders.where(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
    );
    
    if (existingUser.isNotEmpty) {
      throw Exception('User already exists');
    }
    
    // Validate LSCODE first
    final isValidLSCode = await validateLSCODE(lscode);
    if (!isValidLSCode) {
      throw Exception('Invalid Loading Station Code');
    }
    
    // Generate RCODE
    final rcode = 'R-$lscode-${(_mockRiders.length + 1).toString().padLeft(3, '0')}';
    
    // Create new rider
    final newRider = UserModel(
      id: (_mockRiders.length + 1).toString(),
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      role: UserRole.rider,
      createdAt: DateTime.now(),
      isVerified: false, // Requires admin approval
      lscode: lscode,
      rcode: rcode,
      isOnline: true, // Default online for demo
    );
    
    _mockRiders.add(newRider);
    return newRider;
  }

  // Mock forgot password
  static Future<bool> forgotPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final userExists = _mockRiders.any(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
    );
    
    if (!userExists) {
      throw Exception('No account found with this email');
    }
    
    return true; // Always succeed for demo
  }

  // Mock logout
  static Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Update rider online status
  static Future<UserModel> updateOnlineStatus(UserModel rider, bool isOnline) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final updatedRider = rider.copyWith(isOnline: isOnline);
    
    // Update in mock list
    final index = _mockRiders.indexWhere((r) => r.id == rider.id);
    if (index != -1) {
      _mockRiders[index] = updatedRider;
    }
    
    return updatedRider;
  }

  // Update rider location
  static Future<UserModel> updateLocation(
    UserModel rider, 
    double latitude, 
    double longitude
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final updatedRider = rider.copyWith(
      currentLatitude: latitude,
      currentLongitude: longitude,
    );
    
    // Update in mock list
    final index = _mockRiders.indexWhere((r) => r.id == rider.id);
    if (index != -1) {
      _mockRiders[index] = updatedRider;
    }
    
    return updatedRider;
  }

  // Get all mock riders (for testing)
  static List<UserModel> getMockRiders() {
    return List.unmodifiable(_mockRiders);
  }

  // Validate LSCODE (Loading Station Code)
  static Future<bool> validateLSCODE(String lscode) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation - accept specific format for Cebu area
    const validLSCodes = [
      'CC001-LH01', // Cebu City - Lahug
      'CC001-IT02', // Cebu City - IT Park
      'CC002-BT01', // Cebu City - Banilad
      'CC002-AS02', // Cebu City - Ayala
      'MD001-UP01', // Mandaue - Umapad
      'MD001-AL02', // Mandaue - Alang-alang
      'TL001-PB01', // Talisay - Poblacion
      'LC001-CT01', // Lapu-Lapu - Centro
    ];
    
    return validLSCodes.contains(lscode.toUpperCase());
  }

  // Get Loading Station info
  static Future<Map<String, String>> getLoadingStationInfo(String lscode) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final stations = {
      'CC001-LH01': {
        'name': 'Lahug Loading Station',
        'address': 'JY Square Mall, Lahug, Cebu City',
        'contact': '09123456789'
      },
      'CC001-IT02': {
        'name': 'IT Park Loading Station',
        'address': 'Cebu IT Park, Lahug, Cebu City',
        'contact': '09234567890'
      },
      'CC002-BT01': {
        'name': 'Banilad Loading Station',
        'address': 'Banilad Town Center, Cebu City',
        'contact': '09345678901'
      },
      'CC002-AS02': {
        'name': 'Ayala Loading Station',
        'address': 'Ayala Center Cebu, Cebu City',
        'contact': '09456789012'
      },
      'MD001-UP01': {
        'name': 'Umapad Loading Station',
        'address': 'Umapad, Mandaue City',
        'contact': '09567890123'
      },
      'MD001-AL02': {
        'name': 'Alang-alang Loading Station',
        'address': 'Alang-alang, Mandaue City',
        'contact': '09678901234'
      },
      'TL001-PB01': {
        'name': 'Talisay Poblacion Station',
        'address': 'Poblacion, Talisay City',
        'contact': '09789012345'
      },
      'LC001-CT01': {
        'name': 'Lapu-Lapu Centro Station',
        'address': 'Centro, Lapu-Lapu City',
        'contact': '09890123456'
      },
    };
    
    return stations[lscode.toUpperCase()] ?? {
      'name': 'Unknown Loading Station',
      'address': 'Address not available',
      'contact': 'Contact not available'
    };
  }
}