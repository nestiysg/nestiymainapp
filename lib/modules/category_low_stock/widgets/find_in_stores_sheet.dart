import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/api_client.dart';
import '../../../api/grocery_api.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../theme/app_theme.dart';

class _ProductListing {
  const _ProductListing({
    required this.retailer,
    required this.product,
    required this.price,
    this.currency,
    this.sourceUrl,
    this.priceValue,
  });

  final String retailer;
  final String product;
  final String price;
  final String? currency;
  final String? sourceUrl;
  // Server-side USD conversion (via a daily-cached FX rate table) used
  // purely as a sort key across mixed-currency results — never shown,
  // `displayPrice` below is what renders. Null when no rate was
  // available for this item's currency.
  /// The price as a number (from the server), used to sort cheapest first.
  final double? priceValue;

  // The model sometimes already bakes the currency into `price` itself
  // (e.g. "SGD 190.00", "From SGD 33.00") — prefixing `currency` again
  // in that case would show "SGD SGD 190.00". Only prefix when it's
  // not already present.
  String get displayPrice {
    final trimmedCurrency = currency?.trim() ?? '';
    final trimmedPrice = price.trim();
    if (trimmedCurrency.isEmpty ||
        trimmedPrice.toUpperCase().contains(trimmedCurrency.toUpperCase())) {
      return trimmedPrice;
    }
    return '$trimmedCurrency $trimmedPrice';
  }

  factory _ProductListing.fromMap(Map<String, dynamic> map) => _ProductListing(
    retailer: map['retailer'] as String? ?? '',
    product: map['product'] as String? ?? '',
    price: map['price'] as String? ?? '',
    currency: map['currency'] as String?,
    sourceUrl: map['sourceUrl'] as String?,
    priceValue: (map['priceValue'] as num?)?.toDouble() ??
        double.tryParse(RegExp(r'\d+(\.\d+)?').firstMatch((map['price'] as String? ?? '').replaceAll(',', ''))?.group(0) ?? ''),
  );
}

class _Source {
  const _Source({required this.title, required this.uri});

  final String title;
  final String uri;

  factory _Source.fromMap(Map<String, dynamic> map) => _Source(
    title: map['title'] as String? ?? map['uri'] as String? ?? 'Source',
    uri: map['uri'] as String? ?? '',
  );
}

/// Bottom sheet for the "Find in Stores" action — asks nestiy.com's
/// store search (grocery.php find_in_stores, Gemini grounded search) and
/// shows retailer/product/price cards, each tappable through to its
/// source page when the backend could attribute one.
class FindInStoresSheet extends StatefulWidget {
  const FindInStoresSheet({super.key, required this.itemName});

  final String itemName;

  static Future<void> show(BuildContext context, String itemName) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FindInStoresSheet(itemName: itemName),
    );
  }

  @override
  State<FindInStoresSheet> createState() => _FindInStoresSheetState();
}

class _FindInStoresSheetState extends State<FindInStoresSheet> {
  bool _isLoading = true;
  bool _needsCountry = false;
  String? _error;
  List<_ProductListing> _items = const [];
  List<_Source> _sources = const [];
  // null = original order, true = cheapest first, false = priciest first.
  // Cheapest first unless the person flips it. Shops in another currency
  // can't be compared, so this is only a guide when currencies differ.
  bool _sortAscending = true;
  DateTime? _searchedAt;

  List<_ProductListing> get _displayedItems {
    final sorted = [..._items];
    sorted.sort((a, b) {
      final priceA = a.priceValue;
      final priceB = b.priceValue;
      if (priceA == null && priceB == null) return 0;
      if (priceA == null) return 1;
      if (priceB == null) return -1;
      return _sortAscending ? priceA.compareTo(priceB) : priceB.compareTo(priceA);
    });
    return sorted;
  }

  void _cycleSort() => setState(() => _sortAscending = !_sortAscending);

  String? get _searchedAgo {
    final at = _searchedAt;
    if (at == null) return null;
    final minutes = DateTime.now().difference(at).inMinutes;
    if (minutes < 2) return 'Prices found just now';
    if (minutes < 60) return 'Prices found $minutes minutes ago';
    final hours = minutes ~/ 60;
    return 'Prices found ${hours == 1 ? '1 hour' : '$hours hours'} ago';
  }


  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    try {
      final data = await GroceryApi().findInStores(widget.itemName);
      final items = (data['items'] as List? ?? [])
          .map((e) => _ProductListing.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      final sources = (data['sources'] as List? ?? [])
          .map((e) => _Source.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      if (!mounted) return;
      setState(() {
        _items = items;
        _sources = sources;
        _searchedAt = data['searchedAt'] is num
            ? DateTime.fromMillisecondsSinceEpoch((data['searchedAt'] as num).toInt())
            : DateTime.now();
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (e.code == 'needs_country') {
          _needsCountry = true;
        } else {
          _error = e.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to search. Please try again.';
      });
    }
  }

  Future<void> _openLink(String url) async {
    if (url.isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 28,
                            color: Color(0xFFD4A017),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ask Nestiy',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.itemName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.greyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: AppTheme.dividerColor),
              Expanded(child: _buildBody(scrollController)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(ScrollController scrollController) {
    if (_isLoading) {
      return const NestiyMessage(
        pose: NestiyPose.flying,
        size: 120,
        title: 'Looking for the best deals…',
        message: 'I’m checking shops near you. This usually takes a few seconds.',
        loading: true,
      );
    }

    if (_needsCountry) {
      return _buildMessage(
        pose: NestiyPose.pointing,
        title: 'Set your country first',
        message: 'Tell me your country in Profile, and I’ll search shops near you.',
        actionLabel: 'Open Settings',
        onAction: () {
          Navigator.of(context).pop();
          Get.toNamed(Routes.PROFILE);
        },
      );
    }

    if (_error != null) {
      return _buildMessage(
        pose: NestiyPose.oops,
        title: 'Oops, that didn’t work',
        message: _error!,
        actionLabel: 'Try Again',
        onAction: () {
          setState(() {
            _isLoading = true;
            _error = null;
          });
          _search();
        },
      );
    }

    if (_items.isEmpty && _sources.isEmpty) {
      return _buildMessage(
        pose: NestiyPose.thinking,
        title: 'No listings found',
        message: 'I couldn’t find this product in any shop right now. Try again later.',
      );
    }

    // Normal case: each card carries its own source link. Fallback
    // (rare): extraction failed but the search still found sources —
    // nothing to attach them to, so show the raw links instead.
    if (_items.isEmpty) {
      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          for (final source in _sources)
            _SourceTile(source: source, onTap: () => _openLink(source.uri)),
        ],
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _searchedAgo ?? '',
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                ),
              ),
              InkWell(
                onTap: _cycleSort,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 16,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _sortAscending ? 'Cheapest first' : 'Most expensive first',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              for (final item in _displayedItems)
                _ListingTile(
                  item: item,
                  onTap: item.sourceUrl == null
                      ? null
                      : () => _openLink(item.sourceUrl!),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessage({
    required NestiyPose pose,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return NestiyMessage(
      pose: pose,
      size: 120,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

class _ListingTile extends StatelessWidget {
  const _ListingTile({required this.item, required this.onTap});

  final _ProductListing item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasLink = onTap != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, hasLink ? 10 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.retailer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.product,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Text(
                    item.displayPrice,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasLink)
            InkWell(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 14,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Visit Store',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.open_in_new_rounded,
                      size: 12,
                      color: AppTheme.primaryColor,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source, required this.onTap});

  final _Source source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(Icons.link_rounded, size: 16, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                source.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 14,
              color: AppTheme.greyTint1,
            ),
          ],
        ),
      ),
    );
  }
}
