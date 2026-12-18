import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../../../shared/widgets/glass_background.dart';

/// The layout of the sign-in screens: one plain background, content centred
/// up to a comfortable width, and scrolling when the keyboard or a small
/// phone leaves too little room. [footer] sits at the bottom when there is
/// space for it.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.footer, this.appBar});

  final Widget child;
  final Widget? footer;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: appBar,
        body: GlassBackground(child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        children: [
                          const Spacer(),
                          child,
                          const Spacer(),
                          if (footer != null) ...[const SizedBox(height: 16), footer!],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        )),
      ),
    );
  }
}
