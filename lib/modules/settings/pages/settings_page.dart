import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/services/family_service.dart';
import '../../../shared/services/theme_service.dart';
import '../../../shared/services/tips_service.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../theme/theme.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_action_tile.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors
          .transparent, // the home screen's glass background shows through
      body: SafeArea(
        child: Obx(
          () => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/images/logo.svg',
                            height: 24,
                            width: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.defaultPadding,
                    0,
                    AppConstants.defaultPadding,
                    28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(title: 'PERSONAL IDENTITY'),
                      const SizedBox(height: 12),
                      _PersonalIdentityCard(
                        isLoading: controller.isLoadingProfile.value,
                        name: controller.displayName.value,
                        email: controller.email.value,
                        onTap: controller.openPersonalIdentity,
                      ),
                      const SizedBox(height: 28),
                      const _SectionTitle(title: 'FAMILY'),
                      const SizedBox(height: 12),
                      const _FamilyCard(),
                      const SizedBox(height: 28),
                      const _SectionTitle(title: 'APPEARANCE'),
                      const SizedBox(height: 12),
                      const _ThemeChooser(),
                      const SizedBox(height: 28),
                      const _SectionTitle(title: 'INFORMATION & SUPPORT'),
                      const SizedBox(height: 12),
                      Container(
                        decoration: AppTheme.glass(radius: 22),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.defaultPadding,
                        ),
                        child: Column(
                          children: [
                            SettingsActionTile(
                              title: 'Take the tour with Nestiy',
                              icon: Icons.tour_outlined,
                              onTap: () => Get.toNamed(Routes.ONBOARDING),
                            ),
                            SettingsActionTile(
                              title: 'Show Nestiy’s tips again',
                              icon: Icons.lightbulb_outline_rounded,
                              onTap: () async {
                                await Get.find<TipsService>().showAllAgain();
                                customSnackBar(
                                  text:
                                      'Nestiy’s tips are back on every screen.',
                                );
                              },
                            ),
                            SettingsActionTile(
                              title: 'Contact Support',
                              icon: Icons.email_outlined,
                              onTap: controller.openContactSupport,
                            ),
                            SettingsActionTile(
                              title: 'About Us',
                              icon: Icons.info_outline,
                              onTap: controller.openAbout,
                            ),
                            SettingsActionTile(
                              title: 'Privacy Policy',
                              icon: Icons.gpp_good_outlined,
                              onTap: controller.openPrivacyPolicy,
                            ),
                            SettingsActionTile(
                              title: 'Delete Account',
                              icon: Icons.delete_outlined,
                              onTap: controller.confirmDeleteAccount,
                              showDivider: false,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      CustomButton(
                        onPressed: controller.isSigningOut.value
                            ? null
                            : controller.signOut,
                        isLoading: controller.isSigningOut.value,
                        isDisabled: controller.isSigningOut.value,
                        label: 'Sign Out',
                        prefixIcon: const Icon(Icons.logout_rounded, size: 22),
                      ),
                    ],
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: AppTheme.greyColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
      ),
    );
  }
}

class _PersonalIdentityCard extends StatelessWidget {
  const _PersonalIdentityCard({
    required this.isLoading,
    required this.name,
    required this.email,
    required this.onTap,
  });

  final bool isLoading;
  final String name;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppTheme.glass(radius: 22),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: AppTheme.glass(radius: 22),
            child: Row(
              children: [
                Expanded(
                  child: isLoading
                      ? const SizedBox(
                          height: 52,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.greyColor,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 24,
                    color: AppTheme.primaryColor,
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

/// Light, dark, or follow the phone.
class _ThemeChooser extends StatelessWidget {
  const _ThemeChooser();

  static const _options = [
    (ThemeMode.system, 'Automatic', Icons.brightness_auto_rounded),
    (ThemeMode.light, 'Light', Icons.light_mode_rounded),
    (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final themes = Get.find<ThemeService>();
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: AppTheme.glass(radius: 22),
      child: Obx(
        () => Row(
          children: [
            for (final (mode, label, icon) in _options)
              Expanded(
                child: _ThemeOption(
                  label: label,
                  icon: icon,
                  selected: themes.mode.value == mode,
                  onTap: () => themes.setMode(mode),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primaryColor.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? AppTheme.primaryColor : AppTheme.greyColor,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.primaryColor : AppTheme.greyColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings > Family: who shares the grocery list.
class _FamilyCard extends StatelessWidget {
  const _FamilyCard();

  @override
  Widget build(BuildContext context) {
    final family = Get.find<FamilyService>();
    return DecoratedBox(
      decoration: AppTheme.glass(radius: 22),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          onTap: () => Get.toNamed(Routes.FAMILY),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Obx(() {
              final s = family.status.value;
              final String title;
              final String subtitle;
              switch (s?.role) {
                case 'owner':
                  title = 'Your family';
                  subtitle =
                      '${s!.members.length} ${s.members.length == 1 ? 'person shares' : 'people share'} your grocery list';
                case 'admin':
                case 'member':
                  title = '${s!.owner?.displayName ?? 'A'}’s family';
                  subtitle =
                      'You’re ${s.role == 'admin' ? 'an admin' : 'a member'}';
                default:
                  title = 'Share with your family';
                  subtitle = 'Invite family members, or join a family';
              }
              return Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: const Icon(
                      Icons.family_restroom_rounded,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.greyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppTheme.greyTint1),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
