import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../theme/app_theme.dart';
import 'controllers/splash_controller.dart';

/// A loading screen with the official logo and the app's name, My Grocery.
/// (The app opens on the phone's own launch screen, which shows the logo.)
class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/images/logo.svg', height: 80),
            const SizedBox(height: 24),
            Text(
              'My Grocery',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textColor),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppTheme.primaryColor),
          ],
        ),
      ),
    );
  }
}
