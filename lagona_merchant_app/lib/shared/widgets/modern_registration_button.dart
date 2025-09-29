import 'package:flutter/material.dart';
import '../controllers/validation_controller.dart';
import 'lagona_button.dart';

/// Smart registration button that integrates with ValidationController
/// Provides automatic state management based on form validation
class ModernRegistrationButton extends StatelessWidget {
  final RegistrationValidationController controller;
  final VoidCallback? onPressed;
  final String text;
  final double? width;

  const ModernRegistrationButton({
    super.key,
    required this.controller,
    this.onPressed,
    this.text = 'Submit Registration',
    this.width,
  });

  String _getButtonText() {
    if (controller.isSubmitting) {
      return 'Creating Account...';
    }

    if (!controller.canSubmitMerchantRegistration) {
      return 'Complete all required fields';
    }

    return text;
  }

  IconData? _getButtonIcon() {
    if (controller.isSubmitting) {
      return null; // Loading indicator will show instead
    }

    if (controller.canSubmitMerchantRegistration) {
      return Icons.person_add;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final canSubmit = controller.canSubmitMerchantRegistration;
        final isSubmitting = controller.isSubmitting;

        return LagonaPrimaryButton(
          text: _getButtonText(),
          onPressed: canSubmit && !isSubmitting ? onPressed : null,
          isLoading: isSubmitting,
          isDisabled: !canSubmit,
          leadingIcon: _getButtonIcon(),
          width: width ?? double.infinity,
        );
      },
    );
  }
}

/// Smart login button for login screens
class ModernLoginButton extends StatelessWidget {
  final LoginValidationController controller;
  final VoidCallback? onPressed;
  final String text;
  final double? width;

  const ModernLoginButton({
    super.key,
    required this.controller,
    this.onPressed,
    this.text = 'Sign In',
    this.width,
  });

  String _getButtonText() {
    if (controller.isSubmitting) {
      return 'Signing In...';
    }

    if (!controller.canSubmitLogin) {
      return 'Enter email and password';
    }

    return text;
  }

  IconData? _getButtonIcon() {
    if (controller.isSubmitting) {
      return null; // Loading indicator will show instead
    }

    if (controller.canSubmitLogin) {
      return Icons.login;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final canSubmit = controller.canSubmitLogin;
        final isSubmitting = controller.isSubmitting;

        return LagonaPrimaryButton(
          text: _getButtonText(),
          onPressed: canSubmit && !isSubmitting ? onPressed : null,
          isLoading: isSubmitting,
          isDisabled: !canSubmit,
          leadingIcon: _getButtonIcon(),
          width: width ?? double.infinity,
        );
      },
    );
  }
}

/// Smart forgot password button
class ModernForgotPasswordButton extends StatelessWidget {
  final ForgotPasswordValidationController controller;
  final VoidCallback? onPressed;
  final String text;
  final double? width;

  const ModernForgotPasswordButton({
    super.key,
    required this.controller,
    this.onPressed,
    this.text = 'Send Reset Link',
    this.width,
  });

  String _getButtonText() {
    if (controller.isSubmitting) {
      return 'Sending Reset...';
    }

    if (!controller.canSubmit) {
      return 'Enter email address';
    }

    return text;
  }

  IconData? _getButtonIcon() {
    if (controller.isSubmitting) {
      return null; // Loading indicator will show instead
    }

    if (controller.canSubmit) {
      return Icons.email;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final canSubmit = controller.canSubmit;
        final isSubmitting = controller.isSubmitting;

        return LagonaPrimaryButton(
          text: _getButtonText(),
          onPressed: canSubmit && !isSubmitting ? onPressed : null,
          isLoading: isSubmitting,
          isDisabled: !canSubmit,
          leadingIcon: _getButtonIcon(),
          width: width ?? double.infinity,
        );
      },
    );
  }
}