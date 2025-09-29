import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

class LagonaTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function()? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final bool showCounter;
  final String? helperText;
  final String? errorText;

  const LagonaTextField({
    super.key,
    this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.fillColor,
    this.contentPadding,
    this.showCounter = false,
    this.helperText,
    this.errorText,
  });

  @override
  State<LagonaTextField> createState() => _LagonaTextFieldState();
}

class _LagonaTextFieldState extends State<LagonaTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    _errorText = widget.errorText;
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(LagonaTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != oldWidget.errorText) {
      setState(() {
        _errorText = widget.errorText;
      });
    }
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _onChanged(String value) {
    // Clear error when user starts typing
    if (_errorText != null) {
      setState(() {
        _errorText = null;
      });
    }
    
    // Validate if validator is provided
    if (widget.validator != null) {
      final error = widget.validator!(value);
      if (error != _errorText) {
        setState(() {
          _errorText = error;
        });
      }
    }
    
    widget.onChanged?.call(value);
  }

  Color get _borderColor {
    if (!widget.enabled) return AppTheme.neutral300;
    if (_errorText != null) return AppTheme.error;
    if (_isFocused) return AppTheme.lagonaPrimaryOrange;
    return AppTheme.neutral300;
  }

  Color get _fillColor {
    if (!widget.enabled) return AppTheme.neutral100;
    return widget.fillColor ?? AppTheme.neutral50;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              widget.label!,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: widget.enabled 
                    ? AppTheme.lagonaDeepBlack 
                    : AppTheme.neutral500,
              ),
            ),
          ),
        ],
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: _borderColor,
              width: _isFocused ? 2 : 1,
            ),
            boxShadow: _isFocused && widget.enabled
                ? [
                    BoxShadow(
                      color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            initialValue: widget.initialValue,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            onChanged: _onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onTap: widget.onTap,
            style: TextStyle(
              fontSize: 16.sp,
              color: widget.enabled 
                  ? AppTheme.lagonaDeepBlack 
                  : AppTheme.neutral500,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral400,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Padding(
                      padding: EdgeInsets.all(12.w),
                      child: widget.prefixIcon,
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? Padding(
                      padding: EdgeInsets.all(12.w),
                      child: widget.suffixIcon,
                    )
                  : null,
              prefixText: widget.prefixText,
              suffixText: widget.suffixText,
              prefixStyle: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral600,
              ),
              suffixStyle: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral600,
              ),
              filled: true,
              fillColor: _fillColor,
              contentPadding: widget.contentPadding ?? 
                  EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              counterText: widget.showCounter ? null : '',
              errorText: null, // We handle error display manually
            ),
          ),
        ),
        
        if (_errorText != null || widget.helperText != null) ...[
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Text(
              _errorText ?? widget.helperText!,
              style: TextStyle(
                fontSize: 12.sp,
                color: _errorText != null 
                    ? AppTheme.error 
                    : AppTheme.neutral500,
              ),
            ),
          ),
        ],
        
        if (widget.maxLength != null && widget.showCounter) ...[
          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${widget.controller?.text.length ?? 0}/${widget.maxLength}',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppTheme.neutral500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Specialized text field widgets
class LagonaPasswordField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool enabled;
  final String? helperText;
  final String? errorText;

  const LagonaPasswordField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.helperText,
    this.errorText,
  });

  @override
  State<LagonaPasswordField> createState() => _LagonaPasswordFieldState();
}

class _LagonaPasswordFieldState extends State<LagonaPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return LagonaTextField(
      label: widget.label ?? 'Password',
      hint: widget.hint ?? 'Enter your password',
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      obscureText: _obscureText,
      enabled: widget.enabled,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      helperText: widget.helperText,
      errorText: widget.errorText,
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: AppTheme.neutral500,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      ),
    );
  }
}

class LagonaPhoneField extends LagonaTextField {
  LagonaPhoneField({
    super.key,
    super.label,
    super.hint,
    super.controller,
    super.focusNode,
    super.validator,
    super.onChanged,
    super.onSubmitted,
    super.enabled,
    super.helperText,
    super.errorText,
  }) : super(
          keyboardType: TextInputType.phone,
          prefixText: '+63 ',
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        );
}

class LagonaEmailField extends LagonaTextField {
  const LagonaEmailField({
    super.key,
    super.label,
    super.hint,
    super.controller,
    super.focusNode,
    super.validator,
    super.onChanged,
    super.onSubmitted,
    super.enabled,
    super.helperText,
    super.errorText,
  }) : super(
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          prefixIcon: const Icon(Icons.email_outlined),
        );
}

class LagonaCurrencyField extends LagonaTextField {
  LagonaCurrencyField({
    super.key,
    super.label,
    super.hint,
    super.controller,
    super.focusNode,
    super.validator,
    super.onChanged,
    super.onSubmitted,
    super.enabled,
    super.helperText,
    super.errorText,
  }) : super(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixText: '₱ ',
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
        );
}