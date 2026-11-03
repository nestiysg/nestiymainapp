import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../api/api_client.dart';
import '../../api/family_api.dart';
import '../../routes/app_routes.dart';
import '../../shared/services/family_service.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/custom_snackbar.dart';
import '../../shared/widgets/nestiy.dart';
import '../../theme/app_theme.dart';

/// Join a family with an invitation code (typed in, or from an invitation link).
class FamilyJoinPage extends StatefulWidget {
  const FamilyJoinPage({super.key});

  @override
  State<FamilyJoinPage> createState() => _FamilyJoinPageState();
}

class _FamilyJoinPageState extends State<FamilyJoinPage> {
  final _code = TextEditingController();
  final _api = FamilyApi();
  bool _busy = false;
  String? _error;
  ({String ownerName, String role})? _invite;

  String get _clean =>
      _code.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is String && arg.length == 8) {
      _code.text = '${arg.substring(0, 4)}-${arg.substring(4)}';
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    FocusScope.of(context).unfocus();
    if (_clean.length != 8) {
      setState(
        () => _error = 'The code has 8 letters and numbers, like ABCD-2345.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final info = await _api.inviteInfo(_clean);
      setState(() => _invite = info);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    setState(() => _busy = true);
    try {
      final status = await _api.join(_clean);
      Get.find<FamilyService>().setStatus(status);
      Get.offAllNamed(Routes.HOME);
      customSnackBar(
        text:
            'Welcome to ${_invite?.ownerName ?? 'the'}’s family! You now see the family’s grocery list.',
      );
    } on ApiException catch (e) {
      setState(() {
        // a full family: say so, without the server's wording about plans
        _error = e.isPlanLimit
            ? 'This family is full. Ask the person who invited you to make room, then try again.'
            : e.message;
        _invite = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: CustomAppBar(
            leadingIcon: Icons.arrow_back,
            title: 'Join a family',
            leadingOnTap: () => Get.back(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            NestiyImage(
              invite == null ? NestiyPose.pointing : NestiyPose.celebrate,
              size: 130,
              float: true,
            ),
            const SizedBox(height: 12),
            if (invite == null) ...[
              Text(
                'Enter your invitation code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'It’s in the invitation your family member sent you.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppTheme.greyColor),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _code,
                textAlign: TextAlign.center,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                maxLength: 9,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
                ],
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                  color: AppTheme.textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'ABCD-2345',
                  counterText: '',
                  fillColor: AppTheme.white,
                  errorText: _error,
                  errorMaxLines: 3,
                ),
                onSubmitted: (_) => _check(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _busy ? null : _check,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Continue'),
              ),
            ] else ...[
              Text(
                '${invite.ownerName} invited you',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                invite.role == 'admin'
                    ? 'You’ll join as an Admin: you can change everything on ${invite.ownerName}’s grocery list.'
                    : 'You’ll join as a Member: you can update how many of each item there are on ${invite.ownerName}’s grocery list.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: AppTheme.greyColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'While you’re in the family you see the family’s list. Your own list is kept and comes back if you leave.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppTheme.greyColor,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _busy ? null : _join,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Join the family'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : () => Get.back(),
                child: const Text('Not now'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
