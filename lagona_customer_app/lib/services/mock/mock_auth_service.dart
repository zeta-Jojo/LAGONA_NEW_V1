import '../../models/user/user_model.dart';
import '../../models/user/user_role.dart';

class MockAuthService {
  // Mock users for testing
  static final List<UserModel> _mockUsers = [
    // Customer
    UserModel(
      id: '1',
      email: 'customer@lagona.com',
      fullName: 'Juan Cruz',
      phoneNumber: '09123456789',
      role: UserRole.customer,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isVerified: true,
      addresses: ['123 Main St, Cebu City', '456 Secondary Ave, Lahug'],
    ),
    
    // Rider
    UserModel(
      id: '2',
      email: 'rider@lagona.com',
      fullName: 'Maria Santos',
      phoneNumber: '09987654321',
      role: UserRole.rider,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      isVerified: true,
      lscode: 'CC001-LH01',
      rcode: 'R-CC001-LH01-001',
    ),
    
    // Merchant
    UserModel(
      id: '3',
      email: 'merchant@lagona.com',
      fullName: 'Pedro Dela Cruz',
      phoneNumber: '09111222333',
      role: UserRole.merchant,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      isVerified: true,
      businessName: 'Pedro\'s Lechon',
      gcashNumber: '09111222333',
    ),
  ];

  // Mock login with delay to simulate network call
  static Future<UserModel?> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // For demo purposes, any password works
    final user = _mockUsers.firstWhere(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
      orElse: () => throw Exception('User not found'),
    );
    
    return user;
  }

  // Mock registration
  static Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? businessName,
    String? lscode,
    String? gcashNumber,
    List<String>? addresses,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Check if user already exists
    final existingUser = _mockUsers.where(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
    );
    
    if (existingUser.isNotEmpty) {
      throw Exception('User already exists');
    }
    
    // Generate mock RCODE for riders
    String? rcode;
    if (role == UserRole.rider && lscode != null) {
      rcode = 'R-$lscode-${(_mockUsers.length + 1).toString().padLeft(3, '0')}';
    }
    
    // Create new user
    final newUser = UserModel(
      id: (_mockUsers.length + 1).toString(),
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      role: role,
      createdAt: DateTime.now(),
      isVerified: false,
      businessName: businessName,
      lscode: lscode,
      rcode: rcode,
      gcashNumber: gcashNumber,
      addresses: addresses,
    );
    
    _mockUsers.add(newUser);
    return newUser;
  }

  // Mock forgot password
  static Future<bool> forgotPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final userExists = _mockUsers.any(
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

  // Get all mock users (for testing)
  static List<UserModel> getMockUsers() {
    return List.unmodifiable(_mockUsers);
  }

  // Validate LSCODE (for riders)
  static Future<bool> validateLSCODE(String lscode) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation - accept specific format
    const validLSCodes = [
      'CC001-LH01', // Cebu City - Lahug
      'CC001-IT02', // Cebu City - IT Park
      'CC002-BT01', // Cebu City - Banilad
      'MD001-UP01', // Mandaue - Umapad
    ];
    
    return validLSCodes.contains(lscode.toUpperCase());
  }

  // Validate business documents (for merchants)
  static Future<bool> validateBusinessDocuments({
    required String businessName,
    required String dtiNumber,
    required String mayorsPermit,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    
    // Mock validation - always succeed for demo
    return businessName.isNotEmpty && 
           dtiNumber.isNotEmpty && 
           mayorsPermit.isNotEmpty;
  }
}