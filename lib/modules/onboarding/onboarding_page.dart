import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/services/tips_service.dart';
import '../../shared/widgets/nestiy.dart';
import '../../theme/app_theme.dart';

class _Slide {
  const _Slide(this.pose, this.title, this.message);
  final NestiyPose pose;
  final String title;
  final String message;
}

/// A short tour with Nestiy, shown once after signing in (Settings can replay it).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    _Slide(
      NestiyPose.hello,
      'Hi, I’m Nestiy!',
      'I’ll help you look after your home: what’s in stock, what to buy, and where your money goes.',
    ),
    _Slide(
      NestiyPose.pointing,
      'Keep track of groceries',
      'Make groups like Fridge or Pantry and add your items. Give each one a low-stock limit, and I’ll '
          'make your shopping list when things run low.',
    ),
    _Slide(
      NestiyPose.idea,
      'Scan to update in a second',
      'Save an item’s QR code and stick it on the shelf. Scan it from the Scan tab to change the stock.',
    ),
    _Slide(
      NestiyPose.working,
      'Budgets made simple',
      'Create budgets and income targets, add what you spend, and set bills or salary to repeat automatically.',
    ),
    _Slide(
      NestiyPose.celebrate,
      'You’re all set!',
      'Look for my tips around the app. You can choose light or dark mode in Settings.',
    ),
  ];

  final _pages = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  Future<void> _finish() async {
    await Get.find<TipsService>().markTourSeen();
    Get.back();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) Get.find<TipsService>().markTourSeen();
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.soft(AppTheme.primaryColor, 0.14), AppTheme.backgroundColor],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedOpacity(
                    opacity: _isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: _isLast ? null : _finish,
                      child: Text('Skip', style: TextStyle(color: AppTheme.greyColor, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final slide = _slides[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            NestiyImage(slide.pose, size: 220, float: true),
                            const SizedBox(height: 28),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textColor),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 15, height: 1.5, color: AppTheme.greyColor),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _index ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _index ? AppTheme.primaryColor : AppTheme.dividerColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(_isLast ? 'Let’s go' : 'Next'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
