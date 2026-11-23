import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../api/api_client.dart';
import '../../api/grocery_api.dart';
import '../../shared/services/data_change_service.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_snackbar.dart';
import '../../shared/widgets/nestiy.dart';
import '../../theme/app_theme.dart';

/// After shopping: a photo of the receipt, Eggi (Gemini on nestiy.com) finds the family's items on
/// it, the person checks the list and the quantities, and only after they confirm is the stock
/// updated (each one counts as a restock). Returns true when the stock changed.
class ReceiptScanPage extends StatefulWidget {
  const ReceiptScanPage({super.key, this.api, this.picker});

  /// Replaced in tests.
  final GroceryApi? api;
  final Future<File?> Function(ImageSource source)? picker;

  @override
  State<ReceiptScanPage> createState() => _ReceiptScanPageState();
}

enum _Step { start, reading, review, saving }

class _ReceiptScanPageState extends State<ReceiptScanPage> {
  late final GroceryApi _api = widget.api ?? GroceryApi();
  _Step _step = _Step.start;
  String? _error;
  ReceiptScan? _scan;
  final _picked = <String>{};
  final _qty = <String, int>{};

  Future<File?> _pick(ImageSource source) async {
    if (widget.picker != null) return widget.picker!(source);
    final x = await ImagePicker().pickImage(source: source, maxWidth: 2000, maxHeight: 2000, imageQuality: 85);
    return x == null ? null : File(x.path);
  }

  Future<void> _scanFrom(ImageSource source) async {
    File? photo;
    try {
      photo = await _pick(source);
    } catch (_) {
      customSnackBar(
        text: source == ImageSource.camera ? 'Couldn’t open the camera.' : 'Couldn’t open your photos.',
        type: SnackBarType.error,
      );
      return;
    }
    if (photo == null) return;
    setState(() {
      _step = _Step.reading;
      _error = null;
    });
    try {
      final scan = await _api.scanReceipt(photo);
      setState(() {
        _scan = scan;
        _picked
          ..clear()
          ..addAll(scan.matches.map((m) => m.itemId));
        _qty
          ..clear()
          ..addEntries(scan.matches.map((m) => MapEntry(m.itemId, m.quantity)));
        _step = _Step.review;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _step = _Step.start;
      });
    }
  }

  Future<void> _confirmAndSave() async {
    final n = _picked.length;
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Update your stock?'),
        content: Text('Eggi will add what you bought to $n ${n == 1 ? 'item' : 'items'}.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Not yet')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Update')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _step = _Step.saving);
    try {
      await _api.applyReceipt({for (final id in _picked) id: _qty[id] ?? 1});
      Get.find<DataChangeService>().notifyDataChanged();
      Get.back(result: true);
      customSnackBar(text: 'Stock updated for $n ${n == 1 ? 'item' : 'items'}.');
    } on ApiException catch (e) {
      setState(() => _step = _Step.review);
      customSnackBar(text: e.message, type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(leadingIcon: Icons.arrow_back, title: 'Scan a receipt', leadingOnTap: () => Get.back()),
      body: SafeArea(
        child: switch (_step) {
          _Step.start => _start(),
          _Step.reading => const Center(
            child: NestiyMessage(
              pose: NestiyPose.thinking,
              title: 'Reading your receipt…',
              message: 'Eggi is matching what you bought to your items.',
              loading: true,
            ),
          ),
          _Step.review || _Step.saving => _review(),
        },
      ),
    );
  }

  Widget _start() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
    children: [
      const Center(child: NestiyImage(NestiyPose.pointing, size: 130, float: true)),
      const SizedBox(height: 8),
      Text(
        'Back from shopping?',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textColor),
      ),
      const SizedBox(height: 8),
      Text(
        'Take a photo of your receipt. Eggi finds your items on it, and you check the list before your stock is updated.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, height: 1.45, color: AppTheme.greyColor),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppTheme.soft(AppTheme.errorColor, 0.10), borderRadius: BorderRadius.circular(12)),
          child: Text(_error!, style: TextStyle(fontSize: 13, color: AppTheme.textColor)),
        ),
      ],
      const SizedBox(height: 24),
      CustomButton(
        key: const ValueKey('receipt-camera'),
        label: 'Take a photo',
        prefixIcon: const Icon(Icons.photo_camera_rounded),
        onPressed: () => _scanFrom(ImageSource.camera),
      ),
      const SizedBox(height: 10),
      CustomButton(
        key: const ValueKey('receipt-gallery'),
        label: 'Choose a photo',
        variant: ButtonVariant.secondary,
        prefixIcon: const Icon(Icons.photo_library_rounded),
        onPressed: () => _scanFrom(ImageSource.gallery),
      ),
      const SizedBox(height: 16),
      Text(
        'Tip: lay the receipt flat in good light, with every line in the picture.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: AppTheme.greyTint1),
      ),
    ],
  );

  Widget _review() {
    final scan = _scan!;
    final saving = _step == _Step.saving;
    if (scan.matches.isEmpty) {
      return Center(
        child: NestiyMessage(
          pose: NestiyPose.oops,
          title: 'None of your items are on this receipt',
          message: scan.unmatched.isEmpty
              ? 'Eggi couldn’t read it. Try another photo, flat and in good light.'
              : 'Eggi read ${scan.unmatched.length} ${scan.unmatched.length == 1 ? 'line' : 'lines'}, but they don’t match your items.',
          actionLabel: 'Try another photo',
          onAction: () => setState(() => _step = _Step.start),
        ),
      );
    }
    final n = _picked.length;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Row(
                children: [
                  const NestiyImage(NestiyPose.celebrate, size: 64),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Found ${scan.matches.length} of your items${scan.store.isNotEmpty ? ' from ${scan.store}' : ''}. '
                      'Untick anything that’s wrong and check the amounts.',
                      style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final m in scan.matches) _matchTile(m, saving),
              if (scan.unmatched.isNotEmpty) ...[
                const SizedBox(height: 8),
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(
                      'Not in your list (${scan.unmatched.length})',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.greyColor),
                    ),
                    children: [
                      for (final l in scan.unmatched)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
                            child: Text(l, style: TextStyle(fontSize: 13, color: AppTheme.greyColor)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: CustomButton(
            key: const ValueKey('receipt-update'),
            label: n == 0 ? 'Choose items to update' : 'Update $n ${n == 1 ? 'item' : 'items'}',
            isLoading: saving,
            isDisabled: n == 0 || saving,
            onPressed: _confirmAndSave,
          ),
        ),
      ],
    );
  }

  Widget _matchTile(ReceiptMatch m, bool saving) {
    final on = _picked.contains(m.itemId);
    final q = _qty[m.itemId] ?? m.quantity;
    final muted = TextStyle(fontSize: 12, color: AppTheme.greyColor);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: on ? AppTheme.primaryColor.withValues(alpha: 0.45) : AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Checkbox(
            key: ValueKey('receipt-pick-${m.itemId}'),
            value: on,
            activeColor: AppTheme.primaryColor,
            onChanged: saving ? null : (v) => setState(() => v == true ? _picked.add(m.itemId) : _picked.remove(m.itemId)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textColor),
                ),
                if (m.groupName.isNotEmpty) Text(m.groupName, style: muted),
                if (m.lines.isNotEmpty)
                  Text('On the receipt: ${m.lines.join(', ')}', style: muted, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  'Stock ${m.currentStock} → ${on ? m.currentStock + q : m.currentStock} ${m.unit}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: on ? AppTheme.greenText : AppTheme.greyColor),
                ),
              ],
            ),
          ),
          _QtyStepper(value: q, enabled: on && !saving, onChanged: (v) => setState(() => _qty[m.itemId] = v)),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.value, required this.enabled, required this.onChanged});
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback? onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: onTap == null ? AppTheme.greyTint1 : AppTheme.primaryColor),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Icons.remove, enabled && value > 1 ? () => onChanged(value - 1) : null),
        SizedBox(
          width: 30,
          child: Text(
            '+$value',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: enabled ? AppTheme.textColor : AppTheme.greyTint1),
          ),
        ),
        btn(Icons.add, enabled && value < 999 ? () => onChanged(value + 1) : null),
      ],
    );
  }
}
