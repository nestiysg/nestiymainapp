// lib/modules/auth/services/auth_service.dart
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../api/api_client.dart';
import '../../../app/config.dart';
import '../../../models/app_user.dart';

/// What happened when an old (Firebase) sign-in was handed over to nestiy.com.
enum HandoffResult { none, signedIn, needsProof, failed }

/// The signed-in Nestiy account. Same accounts as nestiy.com and Smart Office:
/// sign-in goes through the website's `api/auth.php`, which returns a token.
class AuthService extends GetxService {
  AuthService(this.api);

  final ApiClient api;
  final _storage = const FlutterSecureStorage();
  static const _tokenKey = 'nestiy_app_token';

  final Rxn<AppUser> user = Rxn<AppUser>();

  bool get signedIn => user.value != null;
  bool get isAdmin => user.value?.role == 'admin';

  /// Called after sign-in and before sign-out (push notifications register the phone).
  final List<Future<void> Function()> _onSignIn = [];
  final List<Future<void> Function()> _beforeSignOut = [];
  void onSignIn(Future<void> Function() f) => _onSignIn.add(f);
  void beforeSignOut(Future<void> Function() f) => _beforeSignOut.add(f);

  GoogleSignIn? _google;
  bool _checkingSession = false;

  /* ---------------- start-up ---------------- */

  /// Restores the saved sign-in, if the server still accepts it.
  Future<void> restore() async {
    api.onUnauthorized = _onUnauthorized;
    String? saved;
    try {
      saved = await _storage.read(key: _tokenKey);
    } catch (_) {
      saved = null;
    }
    if (saved == null) return;
    api.token = saved;
    try {
      final res = await api.get('auth', 'me');
      final u = res['user'];
      if (u is Map) {
        user.value = AppUser.fromJson(u.cast<String, dynamic>());
        _runSignInHooks();
      } else {
        await _clear();
      }
    } on ApiException catch (e) {
      // Offline: keep the token; screens show the connection problem and retry.
      if (!e.offline) await _clear();
    }
  }

  /// Someone updated from version 1 (Firebase) and is still signed in there.
  bool get hasOldFirebaseSignIn => fb.FirebaseAuth.instance.currentUser != null;

  /// The one-time hand-off: the old Firebase sign-in is swapped for a nestiy.com
  /// sign-in (nestiy.com also copies the latest app data then). When the email
  /// matches an existing nestiy.com account and Firebase never confirmed it,
  /// [password] (of that account) or the emailed [code] is needed first.
  Future<HandoffResult> handOffFromFirebase({String? password, String? code}) async {
    final fbUser = fb.FirebaseAuth.instance.currentUser;
    if (fbUser == null) return HandoffResult.none;
    final idToken = await fbUser.getIdToken(true);
    if (idToken == null) throw ApiException('Your old sign-in has ended. Please sign in again.');
    try {
      final res = await api.post('auth', 'firebase', {
        'idToken': idToken,
        if (fbUser.displayName != null) 'name': fbUser.displayName,
        if (password != null && password.isNotEmpty) 'password': password,
        if (code != null && code.isNotEmpty) 'code': code,
      }, const Duration(seconds: 90));
      await _finish(res);
      await fb.FirebaseAuth.instance.signOut();
      return HandoffResult.signedIn;
    } on ApiException catch (e) {
      if (e.code == 'confirm_link') {
        lastHandoffInfo = e.data;
        return HandoffResult.needsProof;
      }
      if (e.status == 401) {
        // The old sign-in can't be confirmed any more: sign in the usual way.
        await fb.FirebaseAuth.instance.signOut();
      }
      rethrow;
    }
  }

  /// The server's answer to the last hand-off that needs proof (email, emailSent, error).
  Map<String, dynamic>? lastHandoffInfo;

  /// Stops the hand-off and signs out of the old app's account on this phone.
  Future<void> dropOldFirebaseSignIn() => fb.FirebaseAuth.instance.signOut();

  /* ---------------- signing in ---------------- */

  Future<void> login(String email, String password) async {
    final res = await api.post('auth', 'login', {'email': email.trim().toLowerCase(), 'password': password});
    await _finish(res);
  }

  Future<void> register({required String name, required String email, required String password, required String country}) async {
    final res = await api.post('auth', 'register', {'email': email.trim().toLowerCase(), 'password': password, 'country': country});
    await _finish(res);
    if (name.trim().isNotEmpty) {
      try {
        await updateName(name.trim());
      } catch (_) {
        // The account exists; the name can be set later in Profile.
      }
    }
  }

  /// Returns false if the person closed the Google sheet.
  Future<bool> signInWithGoogle() async {
    _google ??= GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: Platform.isIOS ? AppConfig.googleIosClientId : null,
      serverClientId: AppConfig.googleServerClientId,
    );
    final google = _google!;
    await google.signOut().catchError((_) => null); // always show the account picker
    final account = await google.signIn();
    if (account == null) return false;
    final idToken = (await account.authentication).idToken;
    if (idToken == null) throw ApiException('Google did not return a sign-in token. Please try again.');
    final res = await api.post('auth', 'google', {'credential': idToken});
    await _finish(res);
    return true;
  }

  /// Returns false if the person closed the Apple sheet.
  Future<bool> signInWithApple() async {
    final rawNonce = _nonce();
    AuthorizationCredentialAppleID cred;
    try {
      cred = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return false;
      rethrow;
    }
    final token = cred.identityToken;
    if (token == null) throw ApiException('Apple did not return a sign-in token. Please try again.');
    // Apple shares the name only the first time someone signs in to the app.
    final name = [cred.givenName, cred.familyName].whereType<String>().join(' ').trim();
    final res = await api.post('auth', 'apple', {'identityToken': token, 'name': name, 'nonce': rawNonce});
    await _finish(res);
    return true;
  }

  /// Emails a link to choose a new password (the same answer whether or not the email has an account).
  Future<String> forgotPassword(String email) async {
    final res = await api.post('auth', 'forgot_password', {'email': email.trim().toLowerCase()});
    return (res['message'] as String?) ?? 'Please check your inbox.';
  }

  /* ---------------- the account ---------------- */

  Future<void> refresh() async {
    final res = await api.get('auth', 'me');
    final u = res['user'];
    if (u is Map) {
      user.value = AppUser.fromJson(u.cast<String, dynamic>());
    } else {
      await _clear();
    }
  }

  Future<void> updateName(String name) async => _setUser(await api.post('auth', 'update_name', {'name': name}));

  Future<void> updateCountry(String country) async => _setUser(await api.post('auth', 'update_country', {'country': country}));

  Future<void> updateEmail(String email, String password) async =>
      _setUser(await api.post('auth', 'update_email', {'email': email.trim().toLowerCase(), 'password': password}));

  Future<void> changePassword(String current, String next) async {
    final res = await api.post('auth', 'change_password', {'current': current, 'next': next});
    // Changing the password signs out every device; the server sends this one a new token.
    final t = res['token'] as String?;
    if (t != null) await _saveToken(t);
    _setUser(res);
  }

  Future<void> logout() async {
    for (final f in _beforeSignOut) {
      try { await f(); } catch (_) {}
    }
    try {
      await api.post('auth', 'logout');
    } catch (_) {
      // Signing out on this phone is what matters.
    }
    await _google?.signOut().catchError((_) => null);
    await _clear();
  }

  /// Permanently deletes the account and everything saved in it (website too).
  /// A password isn't needed for accounts that sign in with Google or Apple.
  Future<void> deleteAccount({String? password}) async {
    for (final f in _beforeSignOut) {
      try { await f(); } catch (_) {}
    }
    await api.post('auth', 'delete_account', {'confirm': 'DELETE', if (password != null && password.isNotEmpty) 'password': password});
    await _google?.signOut().catchError((_) => null);
    await _clear();
  }

  /* ---------------- helpers ---------------- */

  Future<void> _finish(Map<String, dynamic> res) async {
    final t = res['token'] as String?;
    if (t == null) throw ApiException('Sign-in failed: the server did not return a token. Please try again later.');
    await _saveToken(t);
    _setUser(res);
    _runSignInHooks();
  }

  void _runSignInHooks() {
    for (final f in _onSignIn) {
      f().catchError((_) {});
    }
  }

  void _setUser(Map<String, dynamic> res) {
    final u = res['user'];
    if (u is Map) user.value = AppUser.fromJson(u.cast<String, dynamic>());
  }

  Future<void> _saveToken(String t) async {
    api.token = t;
    try {
      await _storage.write(key: _tokenKey, value: t);
    } catch (_) {
      // Keychain unavailable: stay signed in for this run only.
    }
  }

  Future<void> _clear() async {
    api.token = null;
    user.value = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }

  // A 401 can also mean "wrong current password", so ask the server whether the
  // sign-in itself has ended before signing out.
  Future<void> _onUnauthorized() async {
    if (_checkingSession || api.token == null) return;
    _checkingSession = true;
    try {
      final res = await api.get('auth', 'me');
      if (res['user'] == null) {
        await _clear();
        Get.offAllNamed('/login');
      }
    } catch (_) {
      // Leave things as they are; the next request will tell.
    } finally {
      _checkingSession = false;
    }
  }

  String _nonce([int length = 32]) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final r = Random.secure();
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }
}
