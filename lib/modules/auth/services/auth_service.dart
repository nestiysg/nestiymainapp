// lib/modules/auth/services/auth_service.dart

import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── Sign Up ──────────────────────────────────────────────
  // Strategy: create the Auth user first, then write Firestore profile.
  // If Firestore write fails, we do a best-effort rollback by deleting
  // the newly created Auth account so the user can try again cleanly.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String country,
  }) async {
    UserCredential? credential;

    try {
      // Step 1: Create Firebase Auth user
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Step 2: Write Firestore profile document
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'country': country,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'role': 'user',
        'authProvider': ['password'],
      });
    } on FirebaseAuthException {
      // Auth failed – nothing to roll back, just rethrow
      rethrow;
    } catch (e) {
      // Firestore failed after Auth succeeded – best-effort rollback
      if (credential?.user != null) {
        await credential!.user!.delete().catchError((_) {
          // Silently ignore if delete also fails; surface original error
        });
      }
      rethrow;
    }
  }

  // ── Sign In ──────────────────────────────────────────────
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // ── Sign In with Google ──────────────────────────────────
  // Triggers the Google account picker, exchanges tokens for a Firebase
  // credential, and signs the user in. Default Firebase behavior — if an
  // account with the same email already exists under a different provider,
  // Firebase resolves it according to the project's auth settings.
  Future<UserCredential> signInWithGoogle() async {
    // Step 1: trigger native Google sign-in UI
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      // User dismissed the picker
      throw FirebaseAuthException(
        code: 'sign-in-cancelled',
        message: 'Google sign-in was cancelled.',
      );
    }

    // Step 2: obtain auth tokens
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final AuthCredential googleCredential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Step 3: sign in to Firebase with the Google credential
    UserCredential userCredential;
    try {
      userCredential = await _auth.signInWithCredential(googleCredential);
    } on FirebaseAuthException {
      // Clean up the Google session so the next attempt re-prompts
      await _googleSignIn.signOut().catchError((_) => null);
      rethrow;
    }

    // Step 4: ensure Firestore profile reflects google.com
    await _syncGoogleProfile(userCredential.user!);

    return userCredential;
  }

  // ── Sign In with Apple ────────────────────────────────────
  // iOS-only (gated in the UI, not here). A nonce is generated and its
  // SHA-256 hash sent to Apple; the raw nonce is then passed back to
  // Firebase so it can verify the identity token wasn't replayed.
  Future<UserCredential> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    AuthorizationCredentialAppleID appleCredential;
    try {
      appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        // User dismissed the native sheet
        throw FirebaseAuthException(
          code: 'sign-in-cancelled',
          message: 'Apple sign-in was cancelled.',
        );
      }
      rethrow;
    }

    final idToken = appleCredential.identityToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'sign-in-failed',
        message: 'Apple sign-in did not return an identity token.',
      );
    }

    final oauthCredential = AppleAuthProvider.credentialWithIDToken(
      idToken,
      rawNonce,
      AppleFullPersonName(
        givenName: appleCredential.givenName,
        familyName: appleCredential.familyName,
      ),
    );

    final userCredential = await _auth.signInWithCredential(oauthCredential);

    await _syncAppleProfile(
      userCredential.user!,
      givenName: appleCredential.givenName,
      familyName: appleCredential.familyName,
    );

    return userCredential;
  }

  // ── Sign Out ─────────────────────────────────────────────
  Future<void> signOut() async {
    // Sign out of Google first so the next sign-in re-prompts for the account.
    // Errors here are non-fatal — we still need to drop the Firebase session.
    await _googleSignIn.signOut().catchError((_) => null);
    await _auth.signOut();
  }

  // ── Current User ─────────────────────────────────────────
  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => _auth.currentUser != null;

  // ── Helpers ──────────────────────────────────────────────
  // Creates a Firestore profile on first Google sign-in, or merges the
  // `google.com` provider into an existing profile.
  Future<void> _syncGoogleProfile(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        'name': user.displayName ?? '',
        'email': user.email,
        'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'role': 'user',
        'authProvider': ['google.com'],
      });
    } else {
      await docRef.update({
        'authProvider': FieldValue.arrayUnion(['google.com']),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Creates a Firestore profile on first Apple sign-in, or merges the
  // `apple.com` provider into an existing profile. Apple only returns
  // [givenName]/[familyName] on the very first authorization ever —
  // there's no `user.displayName` fallback the way Google provides
  // one — so they're captured here from that first response rather
  // than read off the User object.
  Future<void> _syncAppleProfile(
    User user, {
    String? givenName,
    String? familyName,
  }) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    final name = [givenName, familyName]
        .where((part) => (part ?? '').trim().isNotEmpty)
        .join(' ')
        .trim();

    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        'name': name.isNotEmpty ? name : (user.displayName ?? ''),
        'email': user.email,
        'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'role': 'user',
        'authProvider': ['apple.com'],
      });
      return;
    }

    final updates = <String, dynamic>{
      'authProvider': FieldValue.arrayUnion(['apple.com']),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    // Only backfill the name if we actually got one this time and the
    // existing profile doesn't have one yet — never clobber a name the
    // user already has set.
    final existingName = (snapshot.data()?['name'] as String? ?? '').trim();
    if (name.isNotEmpty && existingName.isEmpty) {
      updates['name'] = name;
    }
    await docRef.update(updates);
  }

  // A cryptographically random string sent to Apple (hashed) and later
  // back to Firebase (raw) to verify the identity token round-trip
  // wasn't replayed or intercepted.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }
}
