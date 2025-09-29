import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';

enum FieldValidationState {
  initial,
  focused,
  valid,
  invalid,
  loading,
}

/// Modern text field with real-time validation for general text inputs
class ModernTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function(FieldValidationState)? onValidationChanged;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final int? maxLength;
  final int? maxLines;

  const ModernTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onValidationChanged,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.maxLength,
    this.maxLines,
  });

  @override
  State<ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<ModernTextField>
    with TickerProviderStateMixin {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  late AnimationController _animationController;
  
  Timer? _debounceTimer;
  FieldValidationState _validationState = FieldValidationState.initial;
  String? _errorMessage;
  bool _isFocused = false;
  bool _hasBeenTouched = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _animationController.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _hasBeenTouched = true;
        _validateImmediately();
      }
    });
  }

  void _onTextChange() {
    final text = _controller.text;
    widget.onChanged?.call(text);
    
    // Clear error immediately when user starts typing
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
        _validationState = FieldValidationState.focused;
      });
      widget.onValidationChanged?.call(_validationState);
    }
    
    // Debounced validation
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _validateField(text);
    });
  }

  void _validateField(String value) {
    if (!mounted) return;
    
    setState(() {
      _validationState = FieldValidationState.loading;
    });
    
    // Simulate async validation
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      
      String? error;
      if (widget.validator != null) {
        error = widget.validator!(value);
      }
      
      setState(() {
        if (error == null && value.isNotEmpty) {
          _validationState = FieldValidationState.valid;
          _errorMessage = null;
        } else if (error != null && (_hasBeenTouched || value.isNotEmpty)) {
          _validationState = FieldValidationState.invalid;
          _errorMessage = error;
        } else {
          _validationState = FieldValidationState.initial;
          _errorMessage = null;
        }
      });
      
      widget.onValidationChanged?.call(_validationState);
    });
  }

  void _validateImmediately() {
    final text = _controller.text;
    String? error;
    if (widget.validator != null) {
      error = widget.validator!(text);
    }
    
    setState(() {
      if (error == null && text.isNotEmpty) {
        _validationState = FieldValidationState.valid;
        _errorMessage = null;
      } else if (error != null && (_hasBeenTouched || text.isNotEmpty)) {
        _validationState = FieldValidationState.invalid;
        _errorMessage = error;
      } else {
        _validationState = FieldValidationState.initial;
        _errorMessage = null;
      }
    });
    
    widget.onValidationChanged?.call(_validationState);
  }

  Color get _borderColor {
    if (!widget.enabled) return AppTheme.neutral300;
    
    switch (_validationState) {
      case FieldValidationState.valid:
        return AppTheme.success;
      case FieldValidationState.invalid:
        return AppTheme.error;
      case FieldValidationState.loading:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.focused:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.initial:
        return _isFocused ? AppTheme.lagonaPrimaryOrange : AppTheme.neutral300;
    }
  }

  Widget? get _suffixIcon {
    switch (_validationState) {
      case FieldValidationState.valid:
        return Icon(
          Icons.check_circle,
          color: AppTheme.success,
          size: 20.w,
        );
      case FieldValidationState.invalid:
        return Icon(
          Icons.error,
          color: AppTheme.error,
          size: 20.w,
        );
      case FieldValidationState.loading:
        return SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPrimaryOrange),
          ),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: widget.enabled 
                        ? AppTheme.lagonaDeepBlack 
                        : AppTheme.neutral500,
                  ),
                ),
                if (_validationState == FieldValidationState.valid) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.verified,
                    color: AppTheme.success,
                    size: 14.w,
                  ),
                ],
              ],
            ),
          ),
        ],
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: _borderColor,
              width: _isFocused || _validationState == FieldValidationState.valid 
                  ? 2 : 1,
            ),
            boxShadow: _isFocused && widget.enabled
                ? [
                    BoxShadow(
                      color: _borderColor.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : _validationState == FieldValidationState.valid
                    ? [
                        BoxShadow(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
          ),
          child: TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: widget.maxLines != null && widget.maxLines! > 1
                ? TextInputType.multiline
                : widget.keyboardType,
            textInputAction: widget.maxLines != null && widget.maxLines! > 1
                ? TextInputAction.newline
                : TextInputAction.next,
            enabled: widget.enabled,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            onFieldSubmitted: widget.onSubmitted,
            style: TextStyle(
              fontSize: 16.sp,
              color: widget.enabled 
                  ? AppTheme.lagonaDeepBlack 
                  : AppTheme.neutral500,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hint ?? 'Enter text',
              hintStyle: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral400,
                fontWeight: FontWeight.w400,
              ),
              suffixIcon: _suffixIcon != null
                  ? Padding(
                      padding: EdgeInsets.all(12.w),
                      child: _suffixIcon,
                    )
                  : null,
              filled: true,
              fillColor: widget.enabled
                  ? AppTheme.lagonaPureWhite
                  : AppTheme.neutral100,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: widget.maxLines != null && widget.maxLines! > 1 ? 20.h : 16.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              counterText: '', // Hide character counter
            ),
          ),
        ),
        
        // Error message with animation
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _errorMessage != null ? 24.h : 0,
          child: _errorMessage != null
              ? Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 4.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 14.w,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
        
        // Success message
        if (_validationState == FieldValidationState.valid && _controller.text.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.success,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Valid input',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Modern email field with real-time validation and visual feedback
class ModernEmailField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function(FieldValidationState)? onValidationChanged;

  const ModernEmailField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onValidationChanged,
  });

  @override
  State<ModernEmailField> createState() => _ModernEmailFieldState();
}

class _ModernEmailFieldState extends State<ModernEmailField>
    with TickerProviderStateMixin {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  late AnimationController _animationController;
  
  Timer? _debounceTimer;
  FieldValidationState _validationState = FieldValidationState.initial;
  String? _errorMessage;
  bool _isFocused = false;
  bool _hasBeenTouched = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController();
    
    // Animation setup
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _animationController.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _hasBeenTouched = true;
        _validateImmediately();
      }
    });
  }

  void _onTextChange() {
    final text = _controller.text;
    widget.onChanged?.call(text);
    
    // Clear error immediately when user starts typing
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
        _validationState = FieldValidationState.focused;
      });
      widget.onValidationChanged?.call(_validationState);
    }
    
    // Debounced validation
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _validateField(text);
    });
  }

  void _validateField(String value) {
    if (!mounted) return;
    
    setState(() {
      _validationState = FieldValidationState.loading;
    });
    
    // Simulate async validation (you can add actual email existence check here)
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      
      final error = Validators.validateEmail(value);
      setState(() {
        if (error == null && value.isNotEmpty) {
          _validationState = FieldValidationState.valid;
          _errorMessage = null;
        } else if (error != null && (_hasBeenTouched || value.isNotEmpty)) {
          _validationState = FieldValidationState.invalid;
          _errorMessage = error;
        } else {
          _validationState = FieldValidationState.initial;
          _errorMessage = null;
        }
      });
      
      widget.onValidationChanged?.call(_validationState);
    });
  }

  void _validateImmediately() {
    final text = _controller.text;
    final error = Validators.validateEmail(text);
    
    setState(() {
      if (error == null && text.isNotEmpty) {
        _validationState = FieldValidationState.valid;
        _errorMessage = null;
      } else if (error != null && (_hasBeenTouched || text.isNotEmpty)) {
        _validationState = FieldValidationState.invalid;
        _errorMessage = error;
      } else {
        _validationState = FieldValidationState.initial;
        _errorMessage = null;
      }
    });
    
    widget.onValidationChanged?.call(_validationState);
  }

  Color get _borderColor {
    if (!widget.enabled) return AppTheme.neutral300;
    
    switch (_validationState) {
      case FieldValidationState.valid:
        return AppTheme.success;
      case FieldValidationState.invalid:
        return AppTheme.error;
      case FieldValidationState.loading:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.focused:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.initial:
        return _isFocused ? AppTheme.lagonaPrimaryOrange : AppTheme.neutral300;
    }
  }

  Widget? get _suffixIcon {
    switch (_validationState) {
      case FieldValidationState.valid:
        return Icon(
          Icons.check_circle,
          color: AppTheme.success,
          size: 20.w,
        );
      case FieldValidationState.invalid:
        return Icon(
          Icons.error,
          color: AppTheme.error,
          size: 20.w,
        );
      case FieldValidationState.loading:
        return SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPrimaryOrange),
          ),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: widget.enabled 
                        ? AppTheme.lagonaDeepBlack 
                        : AppTheme.neutral500,
                  ),
                ),
                if (_validationState == FieldValidationState.valid) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.verified,
                    color: AppTheme.success,
                    size: 14.w,
                  ),
                ],
              ],
            ),
          ),
        ],
        
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: _borderColor,
                  width: _isFocused || _validationState == FieldValidationState.valid 
                      ? 2 : 1,
                ),
                boxShadow: _isFocused && widget.enabled
                    ? [
                        BoxShadow(
                          color: _borderColor.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : _validationState == FieldValidationState.valid
                        ? [
                            BoxShadow(
                              color: AppTheme.success.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
              ),
              child: TextFormField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: widget.enabled,
                onFieldSubmitted: widget.onSubmitted,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: widget.enabled 
                      ? AppTheme.lagonaDeepBlack 
                      : AppTheme.neutral500,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint ?? 'Enter your email address',
                  hintStyle: TextStyle(
                    fontSize: 16.sp,
                    color: AppTheme.neutral400,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Icon(
                      Icons.email_outlined,
                      color: _isFocused 
                          ? AppTheme.lagonaPrimaryOrange 
                          : AppTheme.neutral500,
                      size: 20.w,
                    ),
                  ),
                  suffixIcon: _suffixIcon != null
                      ? Padding(
                          padding: EdgeInsets.all(12.w),
                          child: _suffixIcon,
                        )
                      : null,
                  filled: true,
                  fillColor: widget.enabled 
                      ? AppTheme.lagonaPureWhite 
                      : AppTheme.neutral100,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            );
          },
        ),
        
        // Error message with animation
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _errorMessage != null ? 24.h : 0,
          child: _errorMessage != null
              ? Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 4.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 14.w,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
        
        // Success message
        if (_validationState == FieldValidationState.valid) ...[
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.success,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Valid email address',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Modern password field with strength indicator and real-time validation
class ModernPasswordField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function(FieldValidationState)? onValidationChanged;
  final bool showStrengthIndicator;

  const ModernPasswordField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onValidationChanged,
    this.showStrengthIndicator = true,
  });

  @override
  State<ModernPasswordField> createState() => _ModernPasswordFieldState();
}

class _ModernPasswordFieldState extends State<ModernPasswordField>
    with TickerProviderStateMixin {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  late AnimationController _animationController;
  
  Timer? _debounceTimer;
  FieldValidationState _validationState = FieldValidationState.initial;
  String? _errorMessage;
  bool _isFocused = false;
  bool _hasBeenTouched = false;
  bool _obscureText = true;
  
  // Password strength
  int _passwordStrength = 0;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _animationController.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _hasBeenTouched = true;
        _validateImmediately();
      }
    });
  }

  void _onTextChange() {
    final text = _controller.text;
    widget.onChanged?.call(text);
    
    _calculatePasswordStrength(text);
    
    // Clear error immediately when user starts typing
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
        _validationState = FieldValidationState.focused;
      });
      widget.onValidationChanged?.call(_validationState);
    }
    
    // Debounced validation
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _validateField(text);
    });
  }

  void _calculatePasswordStrength(String password) {
    int strength = 0;
    
    if (password.length >= 6) {
      strength++;
    }
    if (password.contains(RegExp(r'[A-Z]'))) {
      strength++;
    }
    if (password.contains(RegExp(r'[a-z]'))) {
      strength++;
    }
    if (password.contains(RegExp(r'[0-9]'))) {
      strength++;
    }
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      strength++;
    }
    
    setState(() {
      _passwordStrength = strength;
    });
  }

  void _validateField(String value) {
    if (!mounted) return;
    
    final error = Validators.validatePassword(value);
    setState(() {
      if (error == null && value.isNotEmpty) {
        _validationState = FieldValidationState.valid;
        _errorMessage = null;
      } else if (error != null && (_hasBeenTouched || value.isNotEmpty)) {
        _validationState = FieldValidationState.invalid;
        _errorMessage = error;
      } else {
        _validationState = FieldValidationState.initial;
        _errorMessage = null;
      }
    });
    
    widget.onValidationChanged?.call(_validationState);
  }

  void _validateImmediately() {
    final text = _controller.text;
    final error = Validators.validatePassword(text);
    
    setState(() {
      if (error == null && text.isNotEmpty) {
        _validationState = FieldValidationState.valid;
        _errorMessage = null;
      } else if (error != null && (_hasBeenTouched || text.isNotEmpty)) {
        _validationState = FieldValidationState.invalid;
        _errorMessage = error;
      } else {
        _validationState = FieldValidationState.initial;
        _errorMessage = null;
      }
    });
    
    widget.onValidationChanged?.call(_validationState);
  }

  Color get _borderColor {
    if (!widget.enabled) return AppTheme.neutral300;
    
    switch (_validationState) {
      case FieldValidationState.valid:
        return AppTheme.success;
      case FieldValidationState.invalid:
        return AppTheme.error;
      case FieldValidationState.focused:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.initial:
        return _isFocused ? AppTheme.lagonaPrimaryOrange : AppTheme.neutral300;
      default:
        return AppTheme.neutral300;
    }
  }

  Color get _strengthColor {
    switch (_passwordStrength) {
      case 0:
      case 1:
        return AppTheme.error;
      case 2:
        return AppTheme.warning;
      case 3:
      case 4:
        return AppTheme.lagonaPrimaryOrange;
      case 5:
        return AppTheme.success;
      default:
        return AppTheme.neutral300;
    }
  }

  String get _strengthText {
    switch (_passwordStrength) {
      case 0:
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
      case 4:
        return 'Good';
      case 5:
        return 'Strong';
      default:
        return '';
    }
  }

  Widget? get _suffixIcon {
    switch (_validationState) {
      case FieldValidationState.valid:
        return Icon(
          Icons.check_circle,
          color: AppTheme.success,
          size: 20.w,
        );
      case FieldValidationState.invalid:
        return Icon(
          Icons.error,
          color: AppTheme.error,
          size: 20.w,
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: widget.enabled 
                        ? AppTheme.lagonaDeepBlack 
                        : AppTheme.neutral500,
                  ),
                ),
                if (_validationState == FieldValidationState.valid) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.verified,
                    color: AppTheme.success,
                    size: 14.w,
                  ),
                ],
              ],
            ),
          ),
        ],
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: _borderColor,
              width: _isFocused || _validationState == FieldValidationState.valid 
                  ? 2 : 1,
            ),
            boxShadow: _isFocused && widget.enabled
                ? [
                    BoxShadow(
                      color: _borderColor.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : _validationState == FieldValidationState.valid
                    ? [
                        BoxShadow(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
          ),
          child: TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            obscureText: _obscureText,
            enabled: widget.enabled,
            onFieldSubmitted: widget.onSubmitted,
            style: TextStyle(
              fontSize: 16.sp,
              color: widget.enabled 
                  ? AppTheme.lagonaDeepBlack 
                  : AppTheme.neutral500,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hint ?? 'Enter your password',
              hintStyle: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral400,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.all(12.w),
                child: Icon(
                  Icons.lock_outline,
                  color: _isFocused 
                      ? AppTheme.lagonaPrimaryOrange 
                      : AppTheme.neutral500,
                  size: 20.w,
                ),
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_suffixIcon != null) ...[
                    Padding(
                      padding: EdgeInsets.all(12.w),
                      child: _suffixIcon,
                    ),
                  ],
                  IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                      color: AppTheme.neutral500,
                      size: 20.w,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  ),
                ],
              ),
              filled: true,
              fillColor: widget.enabled 
                  ? AppTheme.lagonaPureWhite 
                  : AppTheme.neutral100,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
          ),
        ),
        
        // Password strength indicator
        if (widget.showStrengthIndicator && _controller.text.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppTheme.neutral50,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppTheme.neutral200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Password Strength',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.neutral600,
                      ),
                    ),
                    Text(
                      _strengthText,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: _strengthColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: List.generate(5, (index) {
                    return Expanded(
                      child: Container(
                        height: 4.h,
                        margin: EdgeInsets.only(right: index < 4 ? 4.w : 0),
                        decoration: BoxDecoration(
                          color: index < _passwordStrength 
                              ? _strengthColor 
                              : AppTheme.neutral200,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
        
        // Error message with animation
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _errorMessage != null ? 24.h : 0,
          child: _errorMessage != null
              ? Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 4.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 14.w,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
        
        // Success message
        if (_validationState == FieldValidationState.valid) ...[
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.success,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Password meets requirements',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Modern Philippine phone number field with auto-formatting
class ModernPhoneField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function(FieldValidationState)? onValidationChanged;

  const ModernPhoneField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.onValidationChanged,
  });

  @override
  State<ModernPhoneField> createState() => _ModernPhoneFieldState();
}

class _ModernPhoneFieldState extends State<ModernPhoneField>
    with TickerProviderStateMixin {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  late AnimationController _animationController;
  
  Timer? _debounceTimer;
  FieldValidationState _validationState = FieldValidationState.initial;
  String? _errorMessage;
  bool _isFocused = false;
  bool _hasBeenTouched = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _animationController.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _hasBeenTouched = true;
        _validateImmediately();
      }
    });
  }

  void _onTextChange() {
    final text = _controller.text;
    final formattedText = _formatPhoneNumber(text);
    
    // Update controller if formatting changed
    if (formattedText != text) {
      final oldSelection = _controller.selection;
      _controller.value = _controller.value.copyWith(
        text: formattedText,
        selection: TextSelection.collapsed(
          offset: _calculateNewCursorPosition(text, formattedText, oldSelection.baseOffset),
        ),
      );
    }
    
    widget.onChanged?.call(formattedText);
    
    // Clear error immediately when user starts typing
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
        _validationState = FieldValidationState.focused;
      });
      widget.onValidationChanged?.call(_validationState);
    }
    
    // Debounced validation
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _validateField(formattedText);
    });
  }

  String _formatPhoneNumber(String input) {
    // Remove all non-digits except +
    String cleaned = input.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Handle different input formats
    if (cleaned.startsWith('+63')) {
      // Already formatted correctly
      return cleaned;
    } else if (cleaned.startsWith('63')) {
      // Add + prefix
      return '+$cleaned';
    } else if (cleaned.startsWith('09')) {
      // Convert 09XXXXXXXXX to +639XXXXXXXXX
      return '+63${cleaned.substring(1)}';
    } else if (cleaned.startsWith('9') && cleaned.length >= 2) {
      // Convert 9XXXXXXXXX to +639XXXXXXXXX
      return '+63$cleaned';
    }
    
    // Return as-is if doesn't match Philippine patterns
    return cleaned;
  }

  int _calculateNewCursorPosition(String oldText, String newText, int oldPosition) {
    // Simple cursor position calculation for phone formatting
    if (newText.length > oldText.length) {
      // Text was added (formatting applied)
      return (oldPosition + (newText.length - oldText.length)).clamp(0, newText.length);
    }
    return oldPosition.clamp(0, newText.length);
  }

  void _validateField(String value) {
    if (!mounted) return;
    
    setState(() {
      _validationState = FieldValidationState.loading;
    });
    
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      
      final error = Validators.validatePhoneNumber(value);
      setState(() {
        if (error == null && value.isNotEmpty) {
          _validationState = FieldValidationState.valid;
          _errorMessage = null;
        } else if (error != null && (_hasBeenTouched || value.isNotEmpty)) {
          _validationState = FieldValidationState.invalid;
          _errorMessage = error;
        } else {
          _validationState = FieldValidationState.initial;
          _errorMessage = null;
        }
      });
      
      widget.onValidationChanged?.call(_validationState);
    });
  }

  void _validateImmediately() {
    final text = _controller.text;
    final error = Validators.validatePhoneNumber(text);
    
    setState(() {
      if (error == null && text.isNotEmpty) {
        _validationState = FieldValidationState.valid;
        _errorMessage = null;
      } else if (error != null && (_hasBeenTouched || text.isNotEmpty)) {
        _validationState = FieldValidationState.invalid;
        _errorMessage = error;
      } else {
        _validationState = FieldValidationState.initial;
        _errorMessage = null;
      }
    });
    
    widget.onValidationChanged?.call(_validationState);
  }

  Color get _borderColor {
    if (!widget.enabled) return AppTheme.neutral300;
    
    switch (_validationState) {
      case FieldValidationState.valid:
        return AppTheme.success;
      case FieldValidationState.invalid:
        return AppTheme.error;
      case FieldValidationState.loading:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.focused:
        return AppTheme.lagonaPrimaryOrange;
      case FieldValidationState.initial:
        return _isFocused ? AppTheme.lagonaPrimaryOrange : AppTheme.neutral300;
    }
  }

  Widget? get _suffixIcon {
    switch (_validationState) {
      case FieldValidationState.valid:
        return Icon(
          Icons.check_circle,
          color: AppTheme.success,
          size: 20.w,
        );
      case FieldValidationState.invalid:
        return Icon(
          Icons.error,
          color: AppTheme.error,
          size: 20.w,
        );
      case FieldValidationState.loading:
        return SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPrimaryOrange),
          ),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: widget.enabled 
                        ? AppTheme.lagonaDeepBlack 
                        : AppTheme.neutral500,
                  ),
                ),
                if (_validationState == FieldValidationState.valid) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.verified,
                    color: AppTheme.success,
                    size: 14.w,
                  ),
                ],
              ],
            ),
          ),
        ],
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: _borderColor,
              width: _isFocused || _validationState == FieldValidationState.valid 
                  ? 2 : 1,
            ),
            boxShadow: _isFocused && widget.enabled
                ? [
                    BoxShadow(
                      color: _borderColor.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : _validationState == FieldValidationState.valid
                    ? [
                        BoxShadow(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
          ),
          child: TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            enabled: widget.enabled,
            onFieldSubmitted: widget.onSubmitted,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+]')),
            ],
            style: TextStyle(
              fontSize: 16.sp,
              color: widget.enabled 
                  ? AppTheme.lagonaDeepBlack 
                  : AppTheme.neutral500,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hint ?? 'e.g., 09123456789 → +639123456789',
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.neutral400,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🇵🇭',
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.phone_outlined,
                      color: _isFocused 
                          ? AppTheme.lagonaPrimaryOrange 
                          : AppTheme.neutral500,
                      size: 20.w,
                    ),
                  ],
                ),
              ),
              suffixIcon: _suffixIcon != null
                  ? Padding(
                      padding: EdgeInsets.all(12.w),
                      child: _suffixIcon,
                    )
                  : null,
              filled: true,
              fillColor: widget.enabled 
                  ? AppTheme.lagonaPureWhite 
                  : AppTheme.neutral100,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
          ),
        ),
        
        // Formatting hint
        if (_isFocused && _controller.text.isEmpty) ...[
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.lagonaPrimaryOrange,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    'Type 09XXXXXXXXX - auto-formats to +639XXXXXXXXX',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.lagonaPrimaryOrange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        // Error message with animation
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _errorMessage != null ? 24.h : 0,
          child: _errorMessage != null
              ? Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 4.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 14.w,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
        
        // Success message
        if (_validationState == FieldValidationState.valid && _controller.text.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.success,
                  size: 14.w,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Valid Philippine phone number',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}