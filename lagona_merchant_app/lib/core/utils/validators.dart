import '../constants/app_constants.dart';

class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    const emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    if (!RegExp(emailRegex).hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    
    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password must be less than ${AppConstants.maxPasswordLength} characters';
    }
    
    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  // Phone number validation (Philippine format)
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Remove all non-digit characters except +
    String cleanNumber = value.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Handle different Philippine phone number formats
    
    // Format 1: +639XXXXXXXXX (12 digits with +)
    if (cleanNumber.startsWith('+639') && cleanNumber.length == 13) {
      String digits = cleanNumber.substring(3); // Remove +63
      if (digits.length == 10 && digits.startsWith('9')) {
        return null; // Valid Philippine mobile number
      }
    }
    
    // Format 2: 639XXXXXXXXX (12 digits without +)  
    if (cleanNumber.startsWith('639') && cleanNumber.length == 12) {
      String digits = cleanNumber.substring(2); // Remove 63
      if (digits.length == 10 && digits.startsWith('9')) {
        return null; // Valid Philippine mobile number
      }
    }
    
    // Format 3: 09XXXXXXXXX (11 digits local format)
    if (cleanNumber.startsWith('09') && cleanNumber.length == 11) {
      String digits = cleanNumber.substring(1); // Remove 0
      if (digits.length == 10 && digits.startsWith('9')) {
        return null; // Valid Philippine mobile number
      }
    }
    
    // Format 4: 9XXXXXXXXX (10 digits without prefix)
    if (cleanNumber.startsWith('9') && cleanNumber.length == 10) {
      return null; // Valid Philippine mobile number
    }
    
    return 'Please enter a valid Philippine phone number (e.g., +639123456789)';
  }

  // Business name validation
  static String? validateBusinessName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Business name is required';
    }
    
    if (value.length < AppConstants.minBusinessNameLength) {
      return 'Business name must be at least ${AppConstants.minBusinessNameLength} characters';
    }
    
    if (value.length > AppConstants.maxBusinessNameLength) {
      return 'Business name must be less than ${AppConstants.maxBusinessNameLength} characters';
    }
    
    return null;
  }

  // Name validation (first name, last name, etc.)
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    
    if (value.length > 50) {
      return '$fieldName must be less than 50 characters';
    }
    
    // Only allow letters, spaces, hyphens, and apostrophes
    if (!RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(value)) {
      return '$fieldName can only contain letters, spaces, hyphens, and apostrophes';
    }
    
    return null;
  }

  // BHCODE validation
  static String? validateBHCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'BHCODE is required';
    }
    
    if (!value.toUpperCase().startsWith(AppConstants.bhCodePrefix)) {
      return 'BHCODE must start with ${AppConstants.bhCodePrefix}';
    }
    
    if (value.length < 10) {
      return 'BHCODE is too short';
    }
    
    return null;
  }

  // LSCODE validation
  static String? validateLSCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'LSCODE is required';
    }
    
    if (!value.toUpperCase().startsWith(AppConstants.lsCodePrefix)) {
      return 'LSCODE must start with ${AppConstants.lsCodePrefix}';
    }
    
    if (value.length < 10) {
      return 'LSCODE is too short';
    }
    
    return null;
  }

  // RCODE validation
  static String? validateRCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'RCODE is required';
    }
    
    if (!value.toUpperCase().startsWith(AppConstants.rCodePrefix)) {
      return 'RCODE must start with ${AppConstants.rCodePrefix}';
    }
    
    if (value.length < 8) {
      return 'RCODE is too short';
    }
    
    return null;
  }

  // Address validation
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required';
    }
    
    if (value.length < 10) {
      return 'Please provide a more detailed address';
    }
    
    if (value.length > 200) {
      return 'Address is too long';
    }
    
    return null;
  }

  // Currency amount validation
  static String? validateAmount(String? value, {double? minAmount, double? maxAmount}) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }
    
    double? amount = double.tryParse(value);
    if (amount == null) {
      return 'Please enter a valid amount';
    }
    
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }
    
    if (minAmount != null && amount < minAmount) {
      return 'Amount must be at least ₱${minAmount.toStringAsFixed(2)}';
    }
    
    if (maxAmount != null && amount > maxAmount) {
      return 'Amount must be less than ₱${maxAmount.toStringAsFixed(2)}';
    }
    
    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    
    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional in most cases
    }
    
    try {
      Uri.parse(value);
      return null;
    } catch (e) {
      return 'Please enter a valid URL';
    }
  }

  // Percentage validation (for commission rates)
  static String? validatePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Percentage is required';
    }
    
    double? percentage = double.tryParse(value);
    if (percentage == null) {
      return 'Please enter a valid percentage';
    }
    
    if (percentage < 0 || percentage > 100) {
      return 'Percentage must be between 0 and 100';
    }
    
    return null;
  }

  // Territory radius validation
  static String? validateTerritoryRadius(String? value) {
    if (value == null || value.isEmpty) {
      return 'Territory radius is required';
    }
    
    double? radius = double.tryParse(value);
    if (radius == null) {
      return 'Please enter a valid radius';
    }
    
    if (radius < AppConstants.minTerritoryRadiusKm) {
      return 'Radius must be at least ${AppConstants.minTerritoryRadiusKm} km';
    }
    
    if (radius > AppConstants.maxTerritoryRadiusKm) {
      return 'Radius must be less than ${AppConstants.maxTerritoryRadiusKm} km';
    }
    
    return null;
  }

  // File validation
  static String? validateFile(String? fileName, List<String> allowedFormats) {
    if (fileName == null || fileName.isEmpty) {
      return 'File is required';
    }
    
    String extension = fileName.split('.').last.toLowerCase();
    if (!allowedFormats.contains(extension)) {
      return 'File must be one of: ${allowedFormats.join(', ')}';
    }
    
    return null;
  }

  // Combined validation for multiple validators
  static String? combineValidators(String? value, List<String? Function(String?)> validators) {
    for (var validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  }
}