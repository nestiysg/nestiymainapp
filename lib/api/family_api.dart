import 'package:get/get.dart';

import 'api_client.dart';

/// Someone in a My Grocery family.
class FamilyPerson {
  const FamilyPerson({required this.id, required this.name, required this.email, this.role});

  final int id;
  final String name;
  final String email;

  /// 'admin' or 'member' (null for the owner).
  final String? role;

  String get displayName => name.trim().isNotEmpty ? name.trim() : email.split('@').first;

  factory FamilyPerson.fromJson(Map<String, dynamic> j) => FamilyPerson(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] as String?) ?? '',
    email: (j['email'] as String?) ?? '',
    role: j['role'] as String?,
  );
}

/// The family this person's grocery list belongs to.
class FamilyStatus {
  const FamilyStatus({required this.role, this.owner, this.members = const [], this.maxMembers = 10});

  /// 'none' (no family yet), 'owner', 'admin' or 'member'.
  final String role;
  final FamilyPerson? owner;
  final List<FamilyPerson> members;
  final int maxMembers;

  bool get isOwner => role == 'owner' || role == 'none';
  bool get canEdit => role != 'member';

  factory FamilyStatus.fromJson(Map<String, dynamic> j) => FamilyStatus(
    role: (j['role'] as String?) ?? 'none',
    owner: j['owner'] is Map ? FamilyPerson.fromJson((j['owner'] as Map).cast<String, dynamic>()) : null,
    members: ((j['members'] as List?) ?? const [])
        .map((e) => FamilyPerson.fromJson((e as Map).cast<String, dynamic>()))
        .toList(),
    maxMembers: (j['maxMembers'] as num?)?.toInt() ?? 10,
  );
}

/// An invitation to share.
class FamilyInvite {
  const FamilyInvite({required this.code, required this.url, required this.message, required this.expiresAt});

  final String code;
  final String url;
  final String message;
  final DateTime expiresAt;

  /// "ABCD-EFGH"
  String get prettyCode => code.length == 8 ? '${code.substring(0, 4)}-${code.substring(4)}' : code;
}

/// My Grocery families on nestiy.com (api/family.php).
class FamilyApi {
  ApiClient get _api => Get.find<ApiClient>();

  Future<FamilyStatus> status() async => FamilyStatus.fromJson(await _api.get('family', 'status'));

  /// [role]: 'admin' or 'member'.
  Future<FamilyInvite> invite(String role) async {
    final r = await _api.post('family', 'invite', {'role': role});
    return FamilyInvite(
      code: r['code'] as String,
      url: r['url'] as String,
      message: r['message'] as String,
      expiresAt: DateTime.fromMillisecondsSinceEpoch((r['expiresAt'] as num).toInt()),
    );
  }

  /// Who sent an invitation, and as what ({ownerName, role}).
  Future<({String ownerName, String role})> inviteInfo(String code) async {
    final r = await _api.get('family', 'invite_info', query: {'code': code});
    return (ownerName: (r['ownerName'] as String?) ?? '', role: (r['role'] as String?) ?? 'member');
  }

  Future<FamilyStatus> join(String code) async => FamilyStatus.fromJson(await _api.post('family', 'join', {'code': code}));

  Future<FamilyStatus> setRole(int memberId, String role) async =>
      FamilyStatus.fromJson(await _api.post('family', 'set_role', {'memberId': memberId, 'role': role}));

  Future<FamilyStatus> remove(int memberId) async =>
      FamilyStatus.fromJson(await _api.post('family', 'remove', {'memberId': memberId}));

  Future<FamilyStatus> leave() async => FamilyStatus.fromJson(await _api.post('family', 'leave'));
}
