// lib/modules/auth/pages/widgets/google_sign_in_button.dart

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../../theme/theme.dart';

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final String label;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    this.label = 'Continue with Google',
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      variant: ButtonVariant.secondary,
      label: label,
      isLoading: isLoading,
      onPressed: onPressed,
      backgroundColor: AppTheme.white,
      foregroundColor: const Color(0xFF1F1F1F),
      borderColor: AppTheme.dividerColor,
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1F1F1F),
      ),
      prefixIcon: SvgPicture.asset('assets/images/google.svg', height: 20),
      loadingColor: AppTheme.primaryColor,
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppTheme.dividerColor, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: TextStyle(
              color: AppTheme.greyTint1,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppTheme.dividerColor, thickness: 1)),
      ],
    );
  }
}
