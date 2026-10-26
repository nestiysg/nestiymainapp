/// The plan My Grocery works under, as nestiy.com reports it
/// (`grocery.php?action=plan`). A family shares its owner's list, so this is
/// the family owner's plan; one plan covers every Nestiy product.
class GroceryPlan {
  const GroceryPlan({
    required this.id,
    required this.name,
    required this.paid,
    required this.unlimited,
    this.expiresAt,
    this.limits = const GroceryLimits(),
    this.usage = const GroceryUsage(),
    this.familyRole = 'owner',
    this.ownIsPro = false,
  });

  final String id;
  final String name;
  final bool paid;
  final bool unlimited;
  final DateTime? expiresAt;
  final GroceryLimits limits;
  final GroceryUsage usage;

  /// owner (their own list), admin or member (someone else's family).
  final String familyRole;

  /// The person's own account has Pro (it shows in their other Nestiy apps,
  /// even when they work on another family's list).
  final bool ownIsPro;

  bool get isPro => paid || unlimited;
  bool get isFamilyOwner => familyRole == 'owner';

  factory GroceryPlan.fromJson(Map<String, dynamic> j, {String familyRole = 'owner', Map<String, dynamic>? own}) {
    final usage = j['usage'] is Map ? (j['usage'] as Map)['grocery'] : null;
    return GroceryPlan(
      id: (j['id'] as String?) ?? 'free',
      name: (j['name'] as String?) ?? 'Free',
      paid: j['paid'] == true,
      unlimited: j['unlimited'] == true,
      expiresAt: j['expiresAt'] is num ? DateTime.fromMillisecondsSinceEpoch((j['expiresAt'] as num).toInt()) : null,
      limits: j['limits'] is Map ? GroceryLimits.fromJson((j['limits'] as Map).cast<String, dynamic>()) : const GroceryLimits(),
      usage: usage is Map ? GroceryUsage.fromJson(usage.cast<String, dynamic>()) : const GroceryUsage(),
      familyRole: familyRole,
      ownIsPro: own == null ? (j['paid'] == true || j['unlimited'] == true) : (own['paid'] == true || own['unlimited'] == true),
    );
  }
}

/// My Grocery's limits; null means no limit.
class GroceryLimits {
  const GroceryLimits({this.family, this.groups, this.itemsPerGroup, this.searchesPerMonth});

  /// Family members besides the owner.
  final int? family;
  final int? groups;
  final int? itemsPerGroup;

  /// Ask Nestiy store searches a calendar month, for the whole family.
  final int? searchesPerMonth;

  bool get none => family == null && groups == null && itemsPerGroup == null && searchesPerMonth == null;

  static int? _n(dynamic v) => v is num ? v.toInt() : null;

  factory GroceryLimits.fromJson(Map<String, dynamic> j) => GroceryLimits(
    family: _n(j['groceryFamily']),
    groups: _n(j['groceryGroups']),
    itemsPerGroup: _n(j['groceryItemsPerGroup']),
    searchesPerMonth: _n(j['grocerySearchesPerMonth']),
  );
}

class GroceryUsage {
  const GroceryUsage({this.familyMembers = 0, this.groups = 0, this.mostItemsInGroup = 0, this.searchesThisMonth = 0});

  final int familyMembers;
  final int groups;
  final int mostItemsInGroup;
  final int searchesThisMonth;

  factory GroceryUsage.fromJson(Map<String, dynamic> j) {
    int n(dynamic v) => v is num ? v.toInt() : 0;
    return GroceryUsage(
      familyMembers: n(j['familyMembers']),
      groups: n(j['groups']),
      mostItemsInGroup: n(j['mostItemsInGroup']),
      searchesThisMonth: n(j['searchesThisMonth']),
    );
  }
}
