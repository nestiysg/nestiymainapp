import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../api/api_client.dart';
import '../../../api/grocery_api.dart';
import '../../../shared/services/family_service.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../theme/app_theme.dart';
import '../models/item_model.dart';

/// "Lasts about 7 days · runs out 3 Dec", "Running out soon", or null while Nestiy is still learning.
String? usageLabel(ItemModel item) {
  final days = item.usageDays;
  if (days == null) return null;
  if (item.isRunningOut) return 'Running out soon';
  final out = item.runOutAt;
  final lasts = 'Lasts about $days ${days == 1 ? 'day' : 'days'}';
  return out == null
      ? lasts
      : '$lasts · runs out ${DateFormat('d MMM').format(out)}';
}

/// "Last stocked today / yesterday / 22 Nov" (the year too when it isn't this year); null when the
/// item has never been stocked (an older website sends no date).
String? lastStockedLabel(ItemModel item, {DateTime? now}) {
  final at = item.lastFilledAt;
  if (at == null) return null;
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final day = DateUtils.dateOnly(at.toLocal());
  final ago = today.difference(day).inDays;
  final when = ago <= 0
      ? 'today'
      : ago == 1
      ? 'yesterday'
      : DateFormat(day.year == today.year ? 'd MMM' : 'd MMM y').format(day);
  return 'Last stocked $when';
}

/// How long the item lasts, and (for the owner and admins) a way to change it.
/// Returns the item as saved, or null when nothing changed.
Future<ItemModel?> showUsageSheet(ItemModel item) => Get.bottomSheet<ItemModel>(
  _UsageSheet(item: item),
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
);

class _UsageSheet extends StatefulWidget {
  const _UsageSheet({required this.item});
  final ItemModel item;

  @override
  State<_UsageSheet> createState() => _UsageSheetState();
}

class _UsageSheetState extends State<_UsageSheet> {
  late int _days = widget.item.usageDays ?? widget.item.usageDaysEstimated ?? 7;
  bool _busy = false;

  ItemModel get item => widget.item;
  bool get _canEdit => Get.find<FamilyService>().canEdit;

  Future<void> _save(int? days) async {
    setState(() => _busy = true);
    try {
      final saved = await GroceryApi().setUsageDays(item.id, days);
      Get.back(result: saved);
      customSnackBar(
        text: days == null
            ? 'Nestiy will work it out from your restocks.'
            : '${item.name} lasts about $days ${days == 1 ? 'day' : 'days'}.',
      );
    } on ApiException catch (e) {
      customSnackBar(text: e.message, type: SnackBarType.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _step(int by) => setState(() => _days = (_days + by).clamp(1, 365));

  @override
  Widget build(BuildContext context) {
    final est = item.usageDaysEstimated;
    final manual = item.usageDaysManual;
    final date = DateFormat('d MMM');
    final String about;
    if (manual != null) {
      about = est == null
          ? 'You set this.'
          : 'You set this. From your restocks, Nestiy would say about $est ${est == 1 ? 'day' : 'days'}.';
    } else if (est != null) {
      about = 'Nestiy worked this out from how often you restock it.';
    } else {
      about =
          'Nestiy learns this from your restocks: after the next one, it can tell you roughly how long it lasts.';
    }
    final muted = TextStyle(
      fontSize: 13,
      height: 1.4,
      color: AppTheme.greyColor,
    );
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: NestiyImage(NestiyPose.working)),
            const SizedBox(height: 6),
            Text(
              'How long does ${item.name} last?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(about, textAlign: TextAlign.center, style: muted),
            if (item.lastFilledAt != null) ...[
              const SizedBox(height: 4),
              Text(
                'Last restocked ${date.format(item.lastFilledAt!)}'
                '${item.runOutAt != null ? ' · runs out around ${date.format(item.runOutAt!)}' : ''}',
                textAlign: TextAlign.center,
                style: muted,
              ),
            ],
            const SizedBox(height: 18),
            if (_canEdit) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundButton(
                    icon: Icons.remove,
                    onTap: _days > 1 && !_busy ? () => _step(-1) : null,
                  ),
                  const SizedBox(width: 18),
                  Column(
                    children: [
                      Text(
                        '$_days',
                        key: const ValueKey('usage-days'),
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textColor,
                        ),
                      ),
                      Text(_days == 1 ? 'day' : 'days', style: muted),
                    ],
                  ),
                  const SizedBox(width: 18),
                  _RoundButton(
                    icon: Icons.add,
                    onTap: _days < 365 && !_busy ? () => _step(1) : null,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              CustomButton(
                label: 'Save',
                isLoading: _busy,
                onPressed: _busy ? null : () => _save(_days),
              ),
              if (manual != null) ...[
                const SizedBox(height: 6),
                CustomButton(
                  label: 'Let Nestiy work it out',
                  variant: ButtonVariant.text,
                  onPressed: _busy ? null : () => _save(null),
                ),
              ],
            ] else ...[
              Text(
                item.usageDays == null
                    ? 'Not known yet.'
                    : 'About ${item.usageDays} days.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'The family owner or an admin can change this.',
                textAlign: TextAlign.center,
                style: muted,
              ),
              const SizedBox(height: 14),
              CustomButton(label: 'OK', onPressed: () => Get.back()),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.primaryColor.withValues(alpha: onTap == null ? 0.05 : 0.12),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
          icon,
          color: onTap == null ? AppTheme.greyTint1 : AppTheme.primaryColor,
        ),
      ),
    ),
  );
}
