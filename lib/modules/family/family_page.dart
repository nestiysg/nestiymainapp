import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/family_api.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/custom_confirm_dialog.dart';
import '../../shared/widgets/nestiy.dart';
import '../../theme/app_theme.dart';
import '../auth/services/auth_service.dart';
import 'family_controller.dart';

const _roleInfo = {
  'admin': (
    'Admin',
    'Can change everything, like you: add and edit groups and items, photos and limits.',
  ),
  'member': (
    'Member',
    'Can update how many of an item you have, for example after shopping or using something up.',
  ),
};

class FamilyPage extends GetView<FamilyController> {
  const FamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: 'Family',
          leadingOnTap: () => Get.back(),
        ),
      ),
      body: Obx(() {
        final s = controller.status.value;
        if (controller.isLoading.value && s == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s == null) {
          return NestiyMessage(
            pose: NestiyPose.oops,
            title: 'Couldn’t load your family',
            message: 'Please check your connection and try again.',
            actionLabel: 'Try again',
            onAction: controller.load,
          );
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          color: AppTheme.primaryColor,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: s.isOwner
                ? _ownerView(context, s)
                : _memberView(context, s),
          ),
        );
      }),
    );
  }

  // ── The account owner (or nobody invited yet) ────────────────
  List<Widget> _ownerView(BuildContext context, FamilyStatus s) {
    final me = Get.find<AuthService>().user.value;
    final full = s.members.length >= s.maxMembers;
    return [
      const NestiyTip(
        id: 'family_intro',
        pose: NestiyPose.hello,
        title: 'Share your grocery list',
        message:
            'Invite your family to use your list from their own phones. Admins can change everything; '
            'members can update how many of an item you have.',
      ),
      _SectionTitle(
        s.members.isEmpty
            ? 'YOUR FAMILY'
            : 'YOUR FAMILY (${s.members.length + 1})',
      ),
      _Card(
        children: [
          _PersonTile(
            name: me?.displayName ?? 'You',
            email: me?.email ?? '',
            badge: 'Owner',
            isYou: true,
          ),
          for (final m in s.members)
            _PersonTile(
              name: m.displayName,
              email: m.email,
              badge: _roleInfo[m.role]?.$1 ?? 'Member',
              onTap: () => _memberActions(context, m),
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Obx(
          () => ElevatedButton.icon(
            onPressed: full || controller.isBusy.value
                ? null
                : () => _invite(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(
              full ? 'Your family is full' : 'Invite a family member',
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ),
      ),
      if (s.members.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Text(
            'Tap someone to change what they can do, or to remove them.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
          ),
        ),
      if (s.members.isEmpty) ...[
        const SizedBox(height: 28),
        _SectionTitle('GOT AN INVITATION?'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => Get.toNamed(Routes.FAMILY_JOIN),
            icon: const Icon(Icons.group_add_outlined),
            label: const Text('Join a family'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ),
      ],
    ];
  }

  // ── Someone in another person's family ───────────────────────
  List<Widget> _memberView(BuildContext context, FamilyStatus s) {
    final owner = s.owner;
    final meId = Get.find<AuthService>().user.value?.id;
    final (roleName, roleText) = _roleInfo[s.role] ?? _roleInfo['member']!;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.soft(AppTheme.primaryColor, 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.fromLTRB(6, 10, 14, 12),
          child: Row(
            children: [
              const NestiyImage(NestiyPose.wink, size: 70),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You’re in ${owner?.displayName ?? 'a'}’s family',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'As $roleName: $roleText',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      _SectionTitle('FAMILY'),
      _Card(
        children: [
          if (owner != null)
            _PersonTile(
              name: owner.displayName,
              email: owner.email,
              badge: 'Owner',
            ),
          for (final m in s.members)
            _PersonTile(
              name: m.displayName,
              email: m.email,
              badge: _roleInfo[m.role]?.$1 ?? 'Member',
              isYou: m.id == meId,
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Obx(
          () => OutlinedButton.icon(
            onPressed: controller.isBusy.value
                ? null
                : () async {
                    final ok = await showCustomConfirmDialog(
                      context: context,
                      title: 'Leave the family?',
                      message:
                          'You’ll stop seeing ${owner?.displayName ?? 'this'}’s grocery list and go back to your own.',
                      confirmText: 'Leave',
                      confirmTextColor: AppTheme.errorColor,
                    );
                    if (ok) await controller.leave();
                  },
            icon: Icon(Icons.logout_rounded, color: AppTheme.errorColor),
            label: Text(
              'Leave family',
              style: TextStyle(color: AppTheme.errorColor),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              side: BorderSide(
                color: AppTheme.errorColor.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Future<void> _invite(BuildContext context) async {
    final role = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What can they do?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'You can change this later.',
                style: TextStyle(fontSize: 13, color: AppTheme.greyColor),
              ),
              const SizedBox(height: 12),
              for (final r in ['member', 'admin'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: AppTheme.greyTint2,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(ctx).pop(r),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              r == 'admin'
                                  ? Icons.admin_panel_settings_outlined
                                  : Icons.person_outline_rounded,
                              color: AppTheme.primaryColor,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _roleInfo[r]!.$1,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _roleInfo[r]!.$2,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.35,
                                      color: AppTheme.greyColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppTheme.greyTint1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (role == null) return;
    final invite = await controller.createInvite(role);
    if (invite == null || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const NestiyImage(NestiyPose.celebrate, size: 110),
              const SizedBox(height: 8),
              Text(
                'Invitation ready!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Send it to your family member as ${role == 'admin' ? 'an admin' : 'a member'}. '
                'They need a Nestiy account to join.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppTheme.greyColor,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.greyTint2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      'Invitation code',
                      style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      invite.prettyCode,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: AppTheme.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (buttonContext) => ElevatedButton.icon(
                  onPressed: () {
                    final box = buttonContext.findRenderObject() as RenderBox?;
                    controller.share(
                      invite,
                      origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                    );
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Share invitation'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => controller.copyLink(invite),
                icon: const Icon(Icons.link_rounded),
                label: const Text('Copy link'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Share opens WhatsApp, email, messages and more. The invitation works once and expires in 7 days.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _memberActions(BuildContext context, FamilyPerson m) async {
    final other = m.role == 'admin' ? 'member' : 'admin';
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                m.displayName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${_roleInfo[m.role]?.$1 ?? 'Member'} · ${m.email}',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                other == 'admin'
                    ? Icons.admin_panel_settings_outlined
                    : Icons.person_outline_rounded,
              ),
              title: Text('Make ${_roleInfo[other]!.$1.toLowerCase()}'),
              subtitle: Text(_roleInfo[other]!.$2),
              onTap: () => Navigator.of(ctx).pop('role'),
            ),
            ListTile(
              leading: Icon(
                Icons.person_remove_outlined,
                color: AppTheme.errorColor,
              ),
              title: Text(
                'Remove from family',
                style: TextStyle(color: AppTheme.errorColor),
              ),
              onTap: () => Navigator.of(ctx).pop('remove'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'role') {
      await controller.setRole(m, other);
    } else if (choice == 'remove') {
      final ok = await showCustomConfirmDialog(
        context: context,
        title: 'Remove ${m.displayName}?',
        message:
            'They’ll stop seeing your grocery list. You can invite them again later.',
        confirmText: 'Remove',
        confirmTextColor: AppTheme.errorColor,
      );
      if (ok) await controller.remove(m);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: AppTheme.greyColor,
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: 64, color: AppTheme.dividerColor),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.name,
    required this.email,
    required this.badge,
    this.isYou = false,
    this.onTap,
  });

  final String name;
  final String email;
  final String badge;
  final bool isYou;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
        child: Text(
          initial,
          style: const TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      title: Text(
        isYou ? '$name (you)' : name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppTheme.textColor,
        ),
      ),
      subtitle: Text(
        email,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: AppTheme.greyColor),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badge == 'Owner'
                  ? AppTheme.primaryColor.withValues(alpha: 0.15)
                  : AppTheme.greyTint2,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: badge == 'Owner'
                    ? AppTheme.primaryColor
                    : AppTheme.greyColor,
              ),
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: AppTheme.greyTint1),
        ],
      ),
    );
  }
}
