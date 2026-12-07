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
import '../groups/models/group_model.dart';
import '../membership/membership_notice.dart';
import '../../shared/widgets/glass_background.dart';

/// After shopping: a photo of the receipt, Nestiy (Gemini on nestiy.com) finds the family's items on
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

  /// Found items ticked to mark available (restocked).
  final _picked = <String>{};

  /// Receipt lines ticked to add as new items: index → the group to add to, and the name.
  final _adding = <int, String>{};
  final _newNames = <int, TextEditingController>{};
  List<GroupModel> _groups = const [];

  @override
  void dispose() {
    for (final c in _newNames.values) {
      c.dispose();
    }
    super.dispose();
  }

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
      // the groups new items can go in (only needed when some lines match nothing)
      var groups = const <GroupModel>[];
      if (scan.newItems.isNotEmpty) {
        try {
          groups = await _api.groups(byName: true);
        } catch (_) {}
      }
      for (final c in _newNames.values) {
        c.dispose();
      }
      setState(() {
        _scan = scan;
        _groups = groups;
        _picked
          ..clear()
          ..addAll(scan.matches.map((m) => m.itemId));
        _adding.clear();
        _newNames
          ..clear()
          ..addAll({for (var i = 0; i < scan.newItems.length; i++) i: TextEditingController(text: scan.newItems[i].name)});
        _step = _Step.review;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _step = _Step.start;
      });
    }
  }

  /// Ticking a line to add it asks which group it goes in. Nothing is picked in advance, so each
  /// new item's group is the person's own choice.
  Future<void> _toggleNew(int i, bool on) async {
    if (!on) {
      setState(() => _adding.remove(i));
      return;
    }
    final picked = await _chooseGroup(_newNames[i]!.text.trim(), _adding[i]);
    final group = picked == _newGroup ? await _makeGroup() : picked;
    if (group == null) return;
    setState(() => _adding[i] = group);
  }

  Future<String?> _chooseGroup(String name, String? current) => Get.bottomSheet<String>(
    SafeArea(
      child: Material(
        color: AppTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add “$name” to which group?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textColor),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final g in _groups)
                      ListTile(
                        key: ValueKey('receipt-group-${g.id}'),
                        title: Text(
                          g.name,
                          style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textColor),
                        ),
                        leading: Icon(
                          g.id == current ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                          color: g.id == current ? AppTheme.primaryColor : AppTheme.greyTint1,
                        ),
                        onTap: () => Get.back(result: g.id),
                      ),
                    // A new group, right here (the first one too, when there are none yet)
                    ListTile(
                      key: const ValueKey('receipt-group-new'),
                      leading: const Icon(Icons.create_new_folder_outlined, color: AppTheme.primaryColor),
                      title: Text(
                        _groups.isEmpty ? 'Make your first group' : 'New group',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                      ),
                      subtitle: _groups.isEmpty
                          ? Text('Like Fridge, Pantry or Bathroom', style: TextStyle(color: AppTheme.greyColor))
                          : null,
                      onTap: () => Get.back(result: _newGroup),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    isScrollControlled: true,
  );

  static const _newGroup = '__new__';

  /// Asks for a group name and makes the group; its id, or null if cancelled or refused.
  Future<String?> _makeGroup() async {
    final name = TextEditingController();
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('New group'),
        content: TextField(
          key: const ValueKey('receipt-group-name'),
          controller: name,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Fridge, Pantry'),
          onSubmitted: (_) => Get.back(result: true),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Make group')),
        ],
      ),
    );
    final text = name.text.trim();
    // (not disposed here: the dialog is still closing and uses it; it's freed with the dialog)
    if (ok != true) return null;
    if (text.length < 2) {
      customSnackBar(text: 'A group name needs at least 2 letters.', type: SnackBarType.error);
      return null;
    }
    try {
      final g = await _api.saveGroup(name: text);
      setState(() => _groups = [..._groups, g]);
      Get.find<DataChangeService>().notifyDataChanged();
      return g.id;
    } on ApiException catch (e) {
      if (!showIfLimitReached(e)) customSnackBar(text: e.message, type: SnackBarType.error);
      return null;
    }
  }

  String _groupName(String id) => _groups.firstWhereOrNull((g) => g.id == id)?.name ?? '';

  /// Enough to make the item available again (the counts stay hidden), and at least one, so an
  /// item that was still available counts as restocked.
  static int _bought(ReceiptMatch m) {
    final limit = m.lowStockLimit < 1 ? 1 : m.lowStockLimit;
    final missing = limit - m.currentStock;
    return missing > 1 ? missing : 1;
  }

  Future<void> _confirmAndSave() async {
    final n = _picked.length;
    final m = _adding.length;
    final parts = [
      if (n > 0) 'mark $n ${n == 1 ? 'item' : 'items'} as available',
      if (m > 0) 'add $m new ${m == 1 ? 'item' : 'items'} to your list',
    ];
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Update your list?'),
        content: Text('Nestiy will ${parts.join(' and ')}.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Not yet')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Update')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _step = _Step.saving);
    var added = 0;
    try {
      // bought again: one more of each (the app shows no counts, so it just becomes available)
      if (n > 0) {
        await _api.applyReceipt({
          for (final m in _scan!.matches)
            if (_picked.contains(m.itemId)) m.itemId: _bought(m),
        });
      }
      for (final e in _adding.entries.toList()) {
        await _api.saveItem(groupId: e.value, name: _newNames[e.key]!.text.trim(), unit: 'pcs', lowStockLimit: 1, currentStock: 1);
        added++;
        _adding.remove(e.key);
      }
      Get.find<DataChangeService>().notifyDataChanged();
      Get.back(result: true);
      customSnackBar(text: '${[if (n > 0) '$n marked available', if (added > 0) '$added added to your list'].join(', ')}.');
    } on ApiException catch (e) {
      if (n > 0 || added > 0) Get.find<DataChangeService>().notifyDataChanged();
      setState(() {
        _step = _Step.review;
        if (n > 0) _picked.clear(); // already done
      });
      if (!showIfLimitReached(e)) customSnackBar(text: e.message, type: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(leadingIcon: Icons.arrow_back, title: 'Scan a receipt', leadingOnTap: () => Get.back()),
      body: GlassBackground(child: SafeArea(
        child: switch (_step) {
          _Step.start => _start(),
          _Step.reading => const Center(
            child: NestiyMessage(
              pose: NestiyPose.thinking,
              title: 'Reading your receipt…',
              message: 'Nestiy is matching what you bought to your items.',
              loading: true,
            ),
          ),
          _Step.review || _Step.saving => _review(),
        },
      )),
    );
  }

  Widget _start() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
    children: [
      const Center(child: NestiyImage(NestiyPose.pointing, float: true)),
      const SizedBox(height: 8),
      Text(
        'Back from shopping?',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textColor),
      ),
      const SizedBox(height: 8),
      Text(
        'Take a photo of your receipt. Nestiy finds your items on it, and you check the list before your stock is updated.',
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
    if (scan.matches.isEmpty && scan.newItems.isEmpty) {
      return Center(
        child: NestiyMessage(
          pose: NestiyPose.oops,
          title: 'Nestiy couldn’t read this receipt',
          message: 'Try another photo, flat and in good light.',
          actionLabel: 'Try another photo',
          onAction: () => setState(() => _step = _Step.start),
        ),
      );
    }
    final total = _picked.length + _adding.length;
    final label = StringBuffer();
    if (scan.matches.isNotEmpty) {
      label.write('Found ${scan.matches.length} of your items${scan.store.isNotEmpty ? ' from ${scan.store}' : ''}. ');
      label.write('Untick anything that’s wrong.');
    } else {
      label.write('None of these are in your list yet. Tick the ones to add.');
    }
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Row(
                children: [
                  const NestiyImage(NestiyPose.celebrate),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(label.toString(), style: TextStyle(fontSize: 14, height: 1.4, color: AppTheme.textColor)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final m in scan.matches) _matchTile(m, saving),
              if (scan.newItems.isNotEmpty) ...[
                const SizedBox(height: 8),
                _sectionTitle('NOT IN YOUR LIST (${scan.newItems.length})'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Text('Tick an item to add it, and choose its group.', style: TextStyle(fontSize: 12.5, color: AppTheme.greyColor)),
                ),
                for (var i = 0; i < scan.newItems.length; i++) _newTile(i, scan.newItems[i], saving),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: CustomButton(
            key: const ValueKey('receipt-update'),
            label: total == 0 ? 'Choose items to update' : 'Update $total ${total == 1 ? 'item' : 'items'}',
            isLoading: saving,
            isDisabled: total == 0 || saving,
            onPressed: _confirmAndSave,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
    child: Text(
      t,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: AppTheme.greyColor),
    ),
  );

  /// A glass card; a ticked one gets a green 1 px edge (drawn as an outline, like the glass edge).
  BoxDecoration _tileBox(bool on) {
    final glass = AppTheme.glass(radius: 20);
    if (!on) return glass;
    return glass.copyWith(
      boxShadow: [
        BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.6), spreadRadius: 1),
        ...glass.boxShadow!.skip(1),
      ],
    );
  }

  Widget _matchTile(ReceiptMatch m, bool saving) {
    final on = _picked.contains(m.itemId);
    final muted = TextStyle(fontSize: 12, color: AppTheme.greyColor);
    final wasAvailable = m.currentStock >= (m.lowStockLimit < 1 ? 1 : m.lowStockLimit);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
      decoration: _tileBox(on),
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
                  wasAvailable ? 'Available, restocked' : (on ? 'Not available → Available' : 'Not available'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: on ? AppTheme.greenText : AppTheme.greyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _newTile(int i, ReceiptNewItem n, bool saving) {
    final group = _adding[i];
    final on = group != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
      decoration: _tileBox(on),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            key: ValueKey('receipt-new-$i'),
            value: on,
            activeColor: AppTheme.primaryColor,
            onChanged: saving ? null : (v) => _toggleNew(i, v == true),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: ValueKey('receipt-new-name-$i'),
                  controller: _newNames[i],
                  enabled: !saving,
                  maxLength: 20,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textColor),
                  decoration: const InputDecoration(
                    isDense: true,
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
                Text(
                  'On the receipt: ${n.text}',
                  style: TextStyle(fontSize: 12, color: AppTheme.greyColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (on)
                  InkWell(
                    onTap: saving ? null : () => _toggleNew(i, true),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Add to ${_groupName(group)} · change',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.greenText),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
