// lib/modules/auth/pages/widgets/apple_sign_in_button.dart

import 'package:flutter/material.dart';
import '../../../../shared/widgets/widgets.dart';

/// Matches Apple's Human Interface Guidelines for "Sign in with
/// Apple": solid black, white Apple glyph + label. Only meant to be
/// shown on iOS — gating is the caller's responsibility (see
/// login_page.dart), not this widget's.
class AppleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final String label;

  const AppleSignInButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    this.label = 'Continue with Apple',
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      variant: ButtonVariant.primary,
      label: label,
      isLoading: isLoading,
      onPressed: onPressed,
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      prefixIcon: const Icon(Icons.apple, color: Colors.white, size: 20),
      loadingColor: Colors.white,
    );
  }
}
