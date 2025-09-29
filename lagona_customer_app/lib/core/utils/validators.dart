import '../constants/app_strings.dart';

class Validators {
  // Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    const emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    if (!RegExp(emailPattern).hasMatch(value)) {
      return AppStrings.invalidEmail;
    }
    
    return null;
  }
  
  // Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value.length < 6) {
      return AppStrings.passwordTooShort;
    }
    
    return null;
  }
  
  // Confirm password validation
  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value != password) {
      return AppStrings.passwordNotMatch;
    }
    
    return null;
  }
  
  // Required field validation
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.fieldRequired;
    }
    return null;
  }
  
  // Phone number validation
  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    // Philippine mobile number pattern
    const phonePattern = r'^(09|\+639)\d{9}$';
    if (!RegExp(phonePattern).hasMatch(value.replaceAll(RegExp(r'[\s-]'), ''))) {
      return AppStrings.invalidPhone;
    }
    
    return null;
  }
  
  // Name validation
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    
    return null;
  }
  
  // Loading Station Code validation (LSCODE)
  static String? lscode(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    // LSCODE format: CC001-LH01 (example)
    const lscodePattern = r'^[A-Z]{2}\d{3}-[A-Z]{2}\d{2}$';
    if (!RegExp(lscodePattern).hasMatch(value.toUpperCase())) {
      return 'Invalid Loading Station Code format';
    }
    
    return null;
  }
  
  // Business name validation
  static String? businessName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value.trim().length < 3) {
      return 'Business name must be at least 3 characters';
    }
    
    return null;
  }
  
  // GCash number validation
  static String? gcashNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    // Philippine mobile number for GCash
    return phoneNumber(value);
  }
}