import 'package:cloud_firestore/cloud_firestore.dart';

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
    isActive: isActive,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toMap() => {
    'itemCode': itemCode,
    'name': name,
    'category': category,
    'nameLowercase': nameLowercase,
    'groupId': groupId,
    'groupCode': groupCode,
    'currentStock': currentStock,
    'lowStockLimit': lowStockLimit,
    'isLowStock': isLowStock,
    'unit': unit,
    'qrCode': qrCode,
    'imageUrl': imageUrl,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory ItemModel.fromMap(String id, Map<String, dynamic> map) => ItemModel(
    id: id,
    itemCode: map['itemCode'] as String,
    name: map['name'] as String,
    category: map['category'] as String? ?? map['itemCategory'] as String?,
    nameLowercase:
        map['nameLowercase'] as String? ??
        (map['name'] as String).toLowerCase(),
    groupId: map['groupId'] as String,
    groupCode: map['groupCode'] as String,
    groupName: map['groupName'] as String?,
    currentStock: (map['currentStock'] as num?)?.toInt() ?? 0,
    lowStockLimit: (map['lowStockLimit'] as num?)?.toInt() ?? 0,
    isLowStock: map['isLowStock'] as bool? ?? false,
    unit: map['unit'] as String? ?? 'pcs',
    qrCode: map['qrCode'] as String? ?? '',
    imageUrl: map['imageUrl'] as String?,
    isActive: map['isActive'] as bool? ?? true,
    createdAt: (map['createdAt'] as Timestamp).toDate(),
    updatedAt: (map['updatedAt'] as Timestamp).toDate(),
  );
}
