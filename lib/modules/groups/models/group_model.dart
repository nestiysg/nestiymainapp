class GroupModel {
  final String id; // ID on nestiy.com
  final String groupCode; // e.g. "NST-8829-XJ"
  final String name;
  final int totalItems;
  final int lowStockCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GroupModel({
    required this.id,
    required this.groupCode,
    required this.name,
    this.totalItems = 0,
    this.lowStockCount = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// From the nestiy.com API (grocery.php).
  factory GroupModel.fromJson(Map<String, dynamic> j) => GroupModel(
    id: j['id'] as String,
    groupCode: (j['groupCode'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    totalItems: (j['totalItems'] as num?)?.toInt() ?? 0,
    lowStockCount: (j['lowStockCount'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num?)?.toInt() ?? 0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((j['updatedAt'] as num?)?.toInt() ?? 0),
  );
}
