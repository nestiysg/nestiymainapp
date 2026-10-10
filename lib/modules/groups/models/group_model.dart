import 'package:cloud_firestore/cloud_firestore.dart';

class GroupModel {
  final String id; // Firestore document ID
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

  Map<String, dynamic> toMap() => {
    'groupCode': groupCode,
    'name': name,
    'nameLowercase': name.toLowerCase(),
    'totalItems': totalItems,
    'lowStockCount': lowStockCount,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory GroupModel.fromMap(String id, Map<String, dynamic> map) => GroupModel(
    id: id,
    groupCode: map['groupCode'] as String,
    name: map['name'] as String,
    totalItems: (map['totalItems'] as num?)?.toInt() ?? 0,
    lowStockCount: (map['lowStockCount'] as num?)?.toInt() ?? 0,
    isActive: map['isActive'] as bool? ?? true,
    createdAt: (map['createdAt'] as Timestamp).toDate(),
    updatedAt: (map['updatedAt'] as Timestamp).toDate(),
  );
}
