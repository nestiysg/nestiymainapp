import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;
import 'dart:async';

import '../../shared/widgets/custom_snackbar.dart';

class UserDirectoryController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _functions = FirebaseFunctions.instance;

  final users = <Map<String, dynamic>>[].obs;
  final totalUsers = 0.obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  final searchQuery = ''.obs;
  DocumentSnapshot? lastDocument;
  static const int pageSize = 20;
  Timer? _searchDebounce;

  String? get currentUserId => _auth.currentUser?.uid;

  bool isCurrentUser(String uid) => uid.isNotEmpty && uid == currentUserId;

  bool get _useHttpCallableFallbackForDelete =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static const String _deleteUserEndpoint =
      'https://deleteuseraccount-gf6p44rkkq-uc.a.run.app';

  Future<dynamic> _callDeleteUserViaHttps(String uid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }

    final idToken = await currentUser.getIdToken();
    final uri = Uri.parse(_deleteUserEndpoint);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $idToken',
    };

    Future<Map<String, dynamic>> postJson(Map<String, dynamic> payload) async {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(payload),
      );

      final decoded = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
      final body = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'raw': decoded};

      if (response.statusCode != 200) {
        final message =
            (body['error'] as Map<String, dynamic>?)?['message']?.toString() ??
            body['message']?.toString() ??
            'HTTP ${response.statusCode}';
        throw Exception(message);
      }

      return body;
    }

    final body = await postJson({
      'data': {'targetUid': uid},
    });

    if (body['error'] != null) {
      final message =
          (body['error'] as Map<String, dynamic>)['message']?.toString() ??
          'Unknown function error.';
      throw Exception(message);
    }

    return body['result'] ?? body;
  }

  @override
  void onInit() {
    super.onInit();
    fetchTotalUsers();
    fetchUsers();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  Future<void> fetchTotalUsers() async {
    try {
      final aggregate = await FirebaseFirestore.instance
          .collection('users')
          .count()
          .get();
      totalUsers.value = aggregate.count ?? 0;
    } catch (_) {
      totalUsers.value = 0;
    }
  }

  Future<void> fetchUsers({bool refresh = false}) async {
    if (refresh) {
      users.clear();
      lastDocument = null;
      hasMore.value = true;
    }
    if (isLoading.value || !hasMore.value) return;
    isLoading.value = true;

    try {
      Query query;
      if (searchQuery.value.isNotEmpty) {
        // Firestore range filters on email require ordering by email first.
        final emailPrefix = searchQuery.value.trim().toLowerCase();
        query = _firestore
            .collection('users')
            .orderBy('email')
            .where('email', isGreaterThanOrEqualTo: emailPrefix)
            .where('email', isLessThanOrEqualTo: '$emailPrefix\uf8ff');
      } else {
        query = _firestore
            .collection('users')
            .orderBy('createdAt', descending: true);
      }
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }
      query = query.limit(pageSize);
      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;
        users.addAll(
          snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {...data, 'id': data['id'] ?? doc.id};
          }),
        );
        if (snapshot.docs.length < pageSize) {
          hasMore.value = false;
        }
      } else {
        hasMore.value = false;
      }
    } catch (_) {
      if (users.isEmpty) {
        hasMore.value = false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) {
    final normalized = query.trim().toLowerCase();
    if (searchQuery.value == normalized) return;

    searchQuery.value = normalized;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      fetchUsers(refresh: true);
    });
  }

  Future<bool> deleteUser(String uid) async {
    if (uid.isEmpty) return false;
    if (isCurrentUser(uid)) {
      customSnackBar(
        text: 'You cannot delete your own account from this screen.',
        type: SnackBarType.error,
      );
      return false;
    }

    try {
      final data = _useHttpCallableFallbackForDelete
          ? await _callDeleteUserViaHttps(uid)
          : (await _functions.httpsCallable('deleteUserAccount').call(
              <String, dynamic>{'targetUid': uid},
            )).data;

      final success = data is Map && data['success'] == true;
      if (!success) {
        customSnackBar(
          text: 'Failed to delete user account.',
          type: SnackBarType.error,
        );
        return false;
      }

      customSnackBar(text: 'User account deleted successfully.');
      await fetchTotalUsers();
      return true;
    } on FirebaseFunctionsException catch (e) {
      customSnackBar(
        text: e.message ?? 'Failed to delete user account.',
        type: SnackBarType.error,
      );
      return false;
    } catch (_) {
      customSnackBar(
        text: 'Failed to delete user account.',
        type: SnackBarType.error,
      );
      return false;
    }
  }

  Future<void> makeUserAdmin(String uid) async {
    if (uid.isEmpty) return;
    await _firestore.collection('users').doc(uid).update({
      'isAdmin': true,
      'role': 'admin',
    });

    final index = users.indexWhere((u) => u['id'] == uid);
    if (index == -1) return;

    users[index] = {...users[index], 'isAdmin': true};
  }

  Future<void> removeUserAdmin(String uid) async {
    if (uid.isEmpty) return;
    if (isCurrentUser(uid)) return;

    await _firestore.collection('users').doc(uid).update({
      'isAdmin': false,
      'role': 'user',
    });

    final index = users.indexWhere((u) => u['id'] == uid);
    if (index == -1) return;

    users[index] = {...users[index], 'isAdmin': false, 'role': 'user'};
  }
}
