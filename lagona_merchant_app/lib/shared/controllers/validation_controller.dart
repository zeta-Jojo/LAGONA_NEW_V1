import 'package:flutter/foundation.dart';
import '../widgets/modern_text_fields.dart';

/// Controller to manage form validation state for modern forms
class ValidationController extends ChangeNotifier {
  final Map<String, FieldValidationState> _fieldStates = {};
  final Map<String, String?> _fieldErrors = {};
  
  bool _isFormValid = false;
  bool _isSubmitting = false;

  /// Get the current validation state of a field
  FieldValidationState getFieldState(String fieldName) {
    return _fieldStates[fieldName] ?? FieldValidationState.initial;
  }

  /// Get the current error message for a field
  String? getFieldError(String fieldName) {
    return _fieldErrors[fieldName];
  }

  /// Check if the entire form is valid
  bool get isFormValid => _isFormValid;

  /// Check if form is currently being submitted
  bool get isSubmitting => _isSubmitting;

  /// Update validation state for a specific field
  void updateFieldState(String fieldName, FieldValidationState state, [String? error]) {
    _fieldStates[fieldName] = state;
    _fieldErrors[fieldName] = error;
    
    _updateFormValidState();
    notifyListeners();
  }

  /// Set form submission state
  void setSubmitting(bool submitting) {
    _isSubmitting = submitting;
    notifyListeners();
  }

  /// Validate all fields and return if form is valid
  bool validateForm() {
    _updateFormValidState();
    return _isFormValid;
  }

  /// Reset all field states
  void reset() {
    _fieldStates.clear();
    _fieldErrors.clear();
    _isFormValid = false;
    _isSubmitting = false;
    notifyListeners();
  }

  /// Clear error for a specific field
  void clearFieldError(String fieldName) {
    _fieldErrors[fieldName] = null;
    if (_fieldStates[fieldName] == FieldValidationState.invalid) {
      _fieldStates[fieldName] = FieldValidationState.initial;
    }
    _updateFormValidState();
    notifyListeners();
  }

  /// Set error for a specific field
  void setFieldError(String fieldName, String error) {
    _fieldStates[fieldName] = FieldValidationState.invalid;
    _fieldErrors[fieldName] = error;
    _updateFormValidState();
    notifyListeners();
  }

  /// Update the overall form validation state
  void _updateFormValidState() {
    // Form is valid if all fields are either valid or not touched (initial)
    // and at least one field is valid (meaning user has interacted with form)
    
    final hasValidFields = _fieldStates.values.any(
      (state) => state == FieldValidationState.valid,
    );
    
    final hasInvalidFields = _fieldStates.values.any(
      (state) => state == FieldValidationState.invalid,
    );
    
    final hasLoadingFields = _fieldStates.values.any(
      (state) => state == FieldValidationState.loading,
    );

    // Form is valid if:
    // 1. Has at least one valid field (user has interacted)
    // 2. No invalid fields
    // 3. No loading fields
    _isFormValid = hasValidFields && !hasInvalidFields && !hasLoadingFields;
  }

}

/// Specific controller for login form validation
class LoginValidationController extends ValidationController {
  static const String emailField = 'email';
  static const String passwordField = 'password';

  /// Check if email field is valid
  bool get isEmailValid => getFieldState(emailField) == FieldValidationState.valid;

  /// Check if password field is valid
  bool get isPasswordValid => getFieldState(passwordField) == FieldValidationState.valid;

  /// Check if login form can be submitted
  bool get canSubmitLogin => isEmailValid && isPasswordValid && !isSubmitting;

  /// Get email validation state for UI
  FieldValidationState get emailState => getFieldState(emailField);

  /// Get password validation state for UI
  FieldValidationState get passwordState => getFieldState(passwordField);

  /// Update email validation state
  void updateEmail(FieldValidationState state, [String? error]) {
    updateFieldState(emailField, state, error);
  }

  /// Update password validation state  
  void updatePassword(FieldValidationState state, [String? error]) {
    updateFieldState(passwordField, state, error);
  }

  /// Set login submission state with optional error
  void setLoginSubmitting(bool submitting, [String? loginError]) {
    setSubmitting(submitting);
    
    // If there's a login error, it could be email or general error
    if (loginError != null && !submitting) {
      // Check if error is email-specific
      if (loginError.toLowerCase().contains('email')) {
        setFieldError(emailField, loginError);
      } else {
        // General login error - could set on password or handle separately
        setFieldError(passwordField, loginError);
      }
    }
  }

  /// Get overall login button state for UI
  LoginButtonState get buttonState {
    if (isSubmitting) return LoginButtonState.loading;
    if (canSubmitLogin) return LoginButtonState.enabled;
    return LoginButtonState.disabled;
  }
}

/// Specific controller for registration form validation
class RegistrationValidationController extends ValidationController {
  static const String hubNameField = 'hubName';
  static const String municipalityField = 'municipality';
  static const String provinceField = 'province';
  static const String managerNameField = 'managerName';
  static const String territoryNameField = 'territoryName'; // Optional
  static const String phoneNumberField = 'phoneNumber';
  static const String emailField = 'email';
  static const String passwordField = 'password';
  static const String confirmPasswordField = 'confirmPassword';
  static const String territorySelectionField = 'territorySelection'; // Territory map selection
  static const String territoryBoundariesField = 'territoryBoundaries'; // Territory boundaries defined
  static const String operatingHoursField = 'operatingHours'; // Operating hours validation

  /// Check individual field validations
  bool get isHubNameValid => getFieldState(hubNameField) == FieldValidationState.valid;
  bool get isMunicipalityValid => getFieldState(municipalityField) == FieldValidationState.valid;
  bool get isProvinceValid => getFieldState(provinceField) == FieldValidationState.valid;
  bool get isManagerNameValid => getFieldState(managerNameField) == FieldValidationState.valid;
  bool get isPhoneNumberValid => getFieldState(phoneNumberField) == FieldValidationState.valid;
  bool get isEmailValid => getFieldState(emailField) == FieldValidationState.valid;
  bool get isPasswordValid => getFieldState(passwordField) == FieldValidationState.valid;
  bool get isConfirmPasswordValid => getFieldState(confirmPasswordField) == FieldValidationState.valid;
  bool get isTerritorySelected => getFieldState(territorySelectionField) == FieldValidationState.valid;
  bool get isTerritoryBoundariesDefined => getFieldState(territoryBoundariesField) == FieldValidationState.valid;
  bool get isOperatingHoursValid => getFieldState(operatingHoursField) == FieldValidationState.valid;

  /// Merchant-specific field validations
  bool get isBusinessTypeValid => getFieldState('businessType') == FieldValidationState.valid;
  bool get isBusinessDescriptionValid => getFieldState('businessDescription') == FieldValidationState.valid;
  bool get isAddressValid => getFieldState('address') == FieldValidationState.valid;
  bool get isGCashNumberValid => getFieldState('gcashNumber') == FieldValidationState.valid;
  bool get isDtiDocumentValid => getFieldState('dtiDocument') == FieldValidationState.valid;
  bool get isBusinessLogoValid => getFieldState('businessLogo') == FieldValidationState.valid;
  bool get isGcashQrValid => getFieldState('gcashQr') == FieldValidationState.valid;

  /// Check if registration form can be submitted
  /// Territory name is optional, so not included in validation
  /// Territory selection and boundaries are required for proper business hub registration
  bool get canSubmitRegistration =>
      isHubNameValid &&
      isMunicipalityValid &&
      isProvinceValid &&
      isManagerNameValid &&
      isPhoneNumberValid &&
      isEmailValid &&
      isPasswordValid &&
      isConfirmPasswordValid &&
      isTerritorySelected &&
      isTerritoryBoundariesDefined &&
      !isSubmitting;

  /// Check if merchant registration form can be submitted
  /// For merchant registration, we need different validation requirements
  bool get canSubmitMerchantRegistration =>
      isHubNameValid && // Business name
      isBusinessTypeValid &&
      isBusinessDescriptionValid &&
      isMunicipalityValid &&
      isProvinceValid &&
      isManagerNameValid &&
      isPhoneNumberValid &&
      isGCashNumberValid &&
      isEmailValid &&
      isPasswordValid &&
      isConfirmPasswordValid &&
      isTerritorySelected &&
      isAddressValid && // Restaurant location
      isDtiDocumentValid && // Required document
      !isSubmitting;

  /// Get validation states for UI
  FieldValidationState get hubNameState => getFieldState(hubNameField);
  FieldValidationState get municipalityState => getFieldState(municipalityField);
  FieldValidationState get provinceState => getFieldState(provinceField);
  FieldValidationState get managerNameState => getFieldState(managerNameField);
  FieldValidationState get territoryNameState => getFieldState(territoryNameField);
  FieldValidationState get phoneNumberState => getFieldState(phoneNumberField);
  FieldValidationState get emailState => getFieldState(emailField);
  FieldValidationState get passwordState => getFieldState(passwordField);
  FieldValidationState get confirmPasswordState => getFieldState(confirmPasswordField);
  FieldValidationState get territorySelectionState => getFieldState(territorySelectionField);
  FieldValidationState get territoryBoundariesState => getFieldState(territoryBoundariesField);

  /// Update field validation states
  void updateHubName(FieldValidationState state, [String? error]) {
    updateFieldState(hubNameField, state, error);
  }

  /// Merchant-specific alias for restaurant name validation
  void updateRestaurantName(FieldValidationState state, [String? error]) {
    updateFieldState(hubNameField, state, error); // Uses same field for consistency
  }

  /// Merchant-specific methods
  void updateBusinessName(FieldValidationState state, [String? error]) {
    updateFieldState(hubNameField, state, error);
  }

  void updateBusinessType(FieldValidationState state, [String? error]) {
    updateFieldState('businessType', state, error);
  }

  void updateBusinessDescription(FieldValidationState state, [String? error]) {
    updateFieldState('businessDescription', state, error);
  }

  void updateAddress(FieldValidationState state, [String? error]) {
    updateFieldState('address', state, error);
  }

  void updateGCashNumber(FieldValidationState state, [String? error]) {
    updateFieldState('gcashNumber', state, error);
  }

  void updateMunicipality(FieldValidationState state, [String? error]) {
    updateFieldState(municipalityField, state, error);
  }

  void updateProvince(FieldValidationState state, [String? error]) {
    updateFieldState(provinceField, state, error);
  }

  void updateManagerName(FieldValidationState state, [String? error]) {
    updateFieldState(managerNameField, state, error);
  }

  void updateTerritoryName(FieldValidationState state, [String? error]) {
    updateFieldState(territoryNameField, state, error);
  }

  void updatePhoneNumber(FieldValidationState state, [String? error]) {
    updateFieldState(phoneNumberField, state, error);
  }

  void updateEmail(FieldValidationState state, [String? error]) {
    updateFieldState(emailField, state, error);
  }

  void updatePassword(FieldValidationState state, [String? error]) {
    updateFieldState(passwordField, state, error);
  }

  void updateConfirmPassword(FieldValidationState state, [String? error]) {
    updateFieldState(confirmPasswordField, state, error);
  }

  void updateTerritorySelection(FieldValidationState state, [String? error]) {
    updateFieldState(territorySelectionField, state, error);
  }

  void updateTerritoryBoundaries(FieldValidationState state, [String? error]) {
    updateFieldState(territoryBoundariesField, state, error);
  }

  /// Document validation methods for merchant registration
  void updateDtiDocument(FieldValidationState state, [String? error]) {
    updateFieldState('dtiDocument', state, error);
  }

  void updateBusinessLogo(FieldValidationState state, [String? error]) {
    updateFieldState('businessLogo', state, error);
  }

  void updateGcashQr(FieldValidationState state, [String? error]) {
    updateFieldState('gcashQr', state, error);
  }

  void updateBusinessPermit(FieldValidationState state, [String? error]) {
    updateFieldState('businessPermit', state, error);
  }

  void updateBirDocument(FieldValidationState state, [String? error]) {
    updateFieldState('birDocument', state, error);
  }

  void updateDohDocument(FieldValidationState state, [String? error]) {
    updateFieldState('dohDocument', state, error);
  }

  void updateOperatingHours(FieldValidationState state, [String? error]) {
    updateFieldState(operatingHoursField, state, error);
  }

  /// Set registration submission state with optional error
  void setRegistrationSubmitting(bool submitting, [String? registrationError]) {
    setSubmitting(submitting);
    
    // If there's a registration error, set it on the appropriate field
    if (registrationError != null && !submitting) {
      // Check if error is field-specific
      if (registrationError.toLowerCase().contains('email')) {
        setFieldError(emailField, registrationError);
      } else if (registrationError.toLowerCase().contains('phone')) {
        setFieldError(phoneNumberField, registrationError);
      } else if (registrationError.toLowerCase().contains('password')) {
        setFieldError(passwordField, registrationError);
      } else {
        // General registration error - could set on hub name as it's the first field
        setFieldError(hubNameField, registrationError);
      }
    }
  }

  /// Get overall registration button state for UI
  LoginButtonState get buttonState {
    if (isSubmitting) return LoginButtonState.loading;
    if (canSubmitRegistration) return LoginButtonState.enabled;
    return LoginButtonState.disabled;
  }

  /// Get completion percentage for progress indication
  double get completionPercentage {
    int validFields = 0;
    final totalFields = 10; // Including territory selection and boundaries, excluding territory name as it's optional

    if (isHubNameValid) validFields++;
    if (isMunicipalityValid) validFields++;
    if (isProvinceValid) validFields++;
    if (isManagerNameValid) validFields++;
    if (isPhoneNumberValid) validFields++;
    if (isEmailValid) validFields++;
    if (isPasswordValid) validFields++;
    if (isConfirmPasswordValid) validFields++;
    if (isTerritorySelected) validFields++;
    if (isTerritoryBoundariesDefined) validFields++;

    return validFields / totalFields;
  }

  /// Get completion percentage for merchant registration
  double get merchantCompletionPercentage {
    int validFields = 0;
    final totalFields = 15; // All required merchant fields

    if (isHubNameValid) validFields++; // Business name
    if (isBusinessTypeValid) validFields++;
    if (isBusinessDescriptionValid) validFields++;
    if (isMunicipalityValid) validFields++;
    if (isProvinceValid) validFields++;
    if (isManagerNameValid) validFields++;
    if (isPhoneNumberValid) validFields++;
    if (isGCashNumberValid) validFields++;
    if (isEmailValid) validFields++;
    if (isPasswordValid) validFields++;
    if (isConfirmPasswordValid) validFields++;
    if (isTerritorySelected) validFields++;
    if (isAddressValid) validFields++; // Restaurant location
    if (isDtiDocumentValid) validFields++; // Required document
    if (isOperatingHoursValid) validFields++; // Operating hours

    return validFields / totalFields;
  }

  /// Check if a specific section is complete
  bool get isBusinessInfoComplete =>
      isHubNameValid && isMunicipalityValid && isProvinceValid && isManagerNameValid && isPhoneNumberValid;

  bool get isTerritoryInfoComplete =>
      isTerritorySelected && isTerritoryBoundariesDefined;

  bool get isCredentialsComplete =>
      isEmailValid && isPasswordValid && isConfirmPasswordValid;
}

/// Specific controller for forgot password form validation
class ForgotPasswordValidationController extends ValidationController {
  static const String emailField = 'email';

  /// Check if email field is valid
  bool get isEmailValid => getFieldState(emailField) == FieldValidationState.valid;

  /// Check if form can be submitted
  bool get canSubmit => isEmailValid && !isSubmitting;

  /// Get email validation state for UI
  FieldValidationState get emailState => getFieldState(emailField);

  /// Update email validation state
  void updateEmail(FieldValidationState state, [String? error]) {
    updateFieldState(emailField, state, error);
  }

  /// Set submission state with optional error
  void setPasswordResetSubmitting(bool submitting, [String? resetError]) {
    setSubmitting(submitting);
    
    if (resetError != null && !submitting) {
      setFieldError(emailField, resetError);
    }
  }

  /// Get button state for UI
  LoginButtonState get buttonState {
    if (isSubmitting) return LoginButtonState.loading;
    if (canSubmit) return LoginButtonState.enabled;
    return LoginButtonState.disabled;
  }
}

/// Enum for login button states
enum LoginButtonState {
  disabled,
  enabled,
  loading,
}