import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/api_client.dart';
import '../../../api/grocery_api.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../theme/app_theme.dart';
import '../../pro/widgets/plan_limit_sheet.dart';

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
  DateTime? _searchedAt;

  // The server already sends the shops cheapest first; this keeps that
  // order even if an older server didn't.
  List<_ProductListing> get _displayedItems {
    final sorted = [..._items];
    sorted.sort((a, b) {
      final priceA = a.priceValue;
      final priceB = b.priceValue;
      if (priceA == null && priceB == null) return 0;
      if (priceA == null) return 1;
      if (priceB == null) return -1;
      return priceA.compareTo(priceB);
    });
    return sorted;
  }

  /// The shop's page for this product when the search found it; otherwise a
  /// web search on the shop's own site (or for the shop and product), so a
  /// tap always leads to the item.
  String _shopUrl(_ProductListing item) {
    final direct = item.sourceUrl;
    if (direct != null && direct.isNotEmpty) return direct;
    String key(String v) => v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final shop = key(item.retailer);
    String? site;
    for (final source in _sources) {
      final host = Uri.tryParse(source.uri)?.host.replaceFirst('www.', '') ?? '';
      final name = key(host.split('.').first);
      if (name.length >= 3 && shop.isNotEmpty && (shop.contains(name) || name.contains(shop))) {
        site = host;
        break;
      }
    }
    final query = site != null ? 'site:$site ${item.product}' : '${item.retailer} ${item.product}';
    return Uri.https('www.google.com', '/search', {'q': query}).toString();
  }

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
      if (e.isPlanLimit) {
        // this month's searches are used up: Nestiy explains, with the way to Pro
        Navigator.of(context).pop();
        showPlanLimit(e);
        return;
      }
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
                          if (!_isLoading && _items.isNotEmpty)
                            const NestiyImage(NestiyPose.talking, size: 52)
                          else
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
                                Text(
                                  'Ask Nestiy',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textColor,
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
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: Row(
            children: [
              Icon(Icons.arrow_upward_rounded, size: 14, color: AppTheme.greyColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  ['Cheapest first', ?_searchedAgo].join(' · '),
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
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
                  onTap: () => _openLink(_shopUrl(item)),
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.retailer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textColor),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.product,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    item.displayPrice,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryColor),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: AppTheme.greyTint1),
              ],
            ),
          ),
        ),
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
