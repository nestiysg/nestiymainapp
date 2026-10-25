import '../../../app/config.dart';

class ItemModel {
  final String id;
  final String itemCode;
  final String name;
  final String? category;
  final String nameLowercase;
  final String groupId;
  final String groupCode;
  final String? groupName;
  final int currentStock;
  final int lowStockLimit;
  final bool isLowStock;
  final String unit;
  final String qrCode;
  final String? imageUrl;

  /// Small copy for lists (320 px) and sharp copy for the full-screen view (1280 px).
  final String? thumbUrl;
  final String? largeUrl;
  final String? photoId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ItemModel({
    required this.id,
    required this.itemCode,
    required this.name,
    this.category,
    required this.nameLowercase,
    required this.groupId,
    required this.groupCode,
    this.groupName,
    this.currentStock = 0,
    this.lowStockLimit = 0,
    this.isLowStock = false,
    required this.unit,
    required this.qrCode,
    this.imageUrl,
    this.thumbUrl,
    this.largeUrl,
    this.photoId,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  ItemModel copyWith({
    String? groupName,
    String? category,
    int? currentStock,
  }) => ItemModel(
    id: id,
    itemCode: itemCode,
    name: name,
    category: category ?? this.category,
    nameLowercase: nameLowercase,
    groupId: groupId,
    groupCode: groupCode,
    groupName: groupName ?? this.groupName,
    currentStock: currentStock ?? this.currentStock,
    lowStockLimit: lowStockLimit,
    isLowStock: isLowStock,
    unit: unit,
    qrCode: qrCode,
    imageUrl: imageUrl,
    thumbUrl: thumbUrl,
    largeUrl: largeUrl,
    photoId: photoId,
    isActive: isActive,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// The photo for lists and for the full-screen view (an older server only sends [imageUrl]).
  String? get listImageUrl => thumbUrl ?? imageUrl;
  String? get viewImageUrl => largeUrl ?? imageUrl;

  /// From the nestiy.com API (grocery.php). [imageUrl] is a full address;
  /// load it with the sign-in token (ApiClient.photoHeaders).
  factory ItemModel.fromJson(Map<String, dynamic> j) => ItemModel(
    id: j['id'] as String,
    itemCode: (j['itemCode'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    category: j['category'] as String?,
    nameLowercase: ((j['name'] as String?) ?? '').toLowerCase(),
    groupId: (j['groupId'] as String?) ?? '',
    groupCode: (j['groupCode'] as String?) ?? '',
    groupName: j['groupName'] as String?,
    currentStock: (j['currentStock'] as num?)?.toInt() ?? 0,
    lowStockLimit: (j['lowStockLimit'] as num?)?.toInt() ?? 0,
    isLowStock: j['isLowStock'] == true,
    unit: (j['unit'] as String?) ?? 'pcs',
    qrCode: (j['qrCode'] as String?) ?? '',
    imageUrl: j['imageUrl'] == null ? null : AppConfig.absolute(j['imageUrl'] as String),
    thumbUrl: j['thumbUrl'] == null ? null : AppConfig.absolute(j['thumbUrl'] as String),
    largeUrl: j['largeUrl'] == null ? null : AppConfig.absolute(j['largeUrl'] as String),
    photoId: j['photoId'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num?)?.toInt() ?? 0),
    updatedAt: DateTime.fromMillisecondsSinceEpoch((j['updatedAt'] as num?)?.toInt() ?? 0),
  );
}
