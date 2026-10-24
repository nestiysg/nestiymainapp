import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_dropdown_field.dart';
import '../../../shared/widgets/custom_searchable_dropdown_field.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../../groups/models/group_model.dart';
import '../controllers/add_item_controller.dart';
import '../widgets/item_image_picker_card.dart';
import '../widgets/qr_management_card.dart';
import '../../../shared/widgets/nestiy.dart';

class AddItemPage extends GetView<AddItemController> {
  const AddItemPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.white,
        appBar: CustomAppBar(
          leadingIcon: Icons.arrow_back,
          title: controller.pageTitle,
          leadingOnTap: () => Get.back(),
        ),
        body: Form(
          key: controller.formKey,
          child: Column(
            children: [
              // ── Scrollable body ─────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const NestiyTip(
                        id: 'add_item',
                        margin: EdgeInsets.only(bottom: 16),
                        message:
                            'Set a low-stock limit and I’ll add the item to your shopping list when '
                            'it runs low. Save its QR code and stick it on the shelf, then scan it '
                            'to update the stock in a second.',
                      ),
                      // ── Group Name ──────────────────────────────
                      _SectionHeader(
                        icon: Icons.account_tree_outlined,
                        label: 'Group Name',
                      ),
                      Obx(
                        () => CustomSearchableDropdownField<GroupModel>(
                          hint: controller.groups.isEmpty
                              ? 'No groups available'
                              : 'Select a group',
                          sheetTitle: 'Select Group',
                          searchHint: 'Search groups...',
                          value: controller.selectedGroup.value,
                          isLoading: controller.isFetchingGroups.value,
                          enabled: controller.groups.isNotEmpty,
                          errorText: controller.isGroupError.value
                              ? 'Please select a group'
                              : null,
                          items: controller.groups,
                          displayStringForOption: (g) => g.name,
                          onChanged: controller.onGroupChanged,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Item Name ───────────────────────────────
                      _SectionHeader(
                        icon: Icons.inventory_2_outlined,
                        label: 'Item Name',
                      ),
                      CustomTextField(
                        controller: controller.nameController,
                        focusNode: controller.nameFocus,
                        hint: 'e.g. Fresh Milk 1L',
                        validator: controller.validateName,
                        textInputAction: TextInputAction.done,
                        maxLength: 20,
                        counterText: '',
                      ),
                      const SizedBox(height: 24),

                      // ── Quantity Type ───────────────────────────
                      _SectionHeader(
                        icon: Icons.scale_outlined,
                        label: 'Quantity Type',
                      ),
                      Obx(
                        () => CustomDropdownField<String>(
                          value: controller.selectedUnit.value,
                          items: AddItemController.unitLabels.entries
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) controller.selectedUnit.value = v;
                          },
                        ),
                      ),

                      const SizedBox(height: 24),
                      // ── Limit ──────────────────────────────────
                      _SectionHeader(icon: Icons.rule_outlined, label: 'Limit'),
                      _StepperField(
                        controller: controller.limitController,
                        onIncrement: controller.incrementLimit,
                        onDecrement: controller.decrementLimit,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.isEditMode
                            ? 'Only the low-stock limit will be updated. Quantity is not affected.'
                            : 'Starting quantity and low-stock limit will both be set to this amount.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.greyColor,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Item Photo ──────────────────────────────
                      _SectionHeader(
                        icon: Icons.image_outlined,
                        label: 'Item Photo',
                      ),
                      Obx(
                        () => ItemImagePickerCard(
                          localFile: controller.pendingLocalImage.value,
                          remoteUrl: controller.remoteImageUrl.value,
                          isUploading: controller.isImageBusy.value,
                          onPickFromGallery: controller.pickImageFromGallery,
                          onPickFromCamera: controller.pickImageFromCamera,
                          onRemove: controller.removeImage,
                        ),
                      ),

                      const SizedBox(height: 24),
                      // ── Item ID ─────────────────────────────────
                      _SectionHeader(
                        icon: Icons.fingerprint_rounded,
                        label: 'Item ID',
                      ),
                      _ReadOnlyIdField(value: controller.itemCode),
                      const SizedBox(height: 8),
                      Text(
                        'System generated ID cannot be changed',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.greyColor,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── QR Code Management ──────────────────────
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller.nameController,
                        builder: (_, value, __) => Obx(
                          () => QrManagementCard(
                            qrData: controller.qrData.value,
                            onShare: controller.shareQrCode,
                            productName: value.text.trim(),
                            groupName:
                                controller.selectedGroup.value?.name ?? '',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // ── Save button (pinned) ────────────────────────────
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppConstants.defaultPadding,
                  12,
                  AppConstants.defaultPadding,
                  AppConstants.bottomPadding,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  border: Border(top: BorderSide(color: AppTheme.dividerColor)),
                ),
                child: Obx(
                  () => CustomButton(
                    label: controller.submitButtonLabel,
                    prefixIcon: const Icon(
                      Icons.save_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    width: double.infinity,
                    isLoading: controller.isLoading.value,
                    onPressed: controller.saveItem,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Section Header (icon + label)
// ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Read-only ID field
// ─────────────────────────────────────────────────────────────
class _ReadOnlyIdField extends StatelessWidget {
  const _ReadOnlyIdField({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.greyColor,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Icon(Icons.lock_outline_rounded, size: 20, color: AppTheme.greyTint1),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Limit stepper: [-] [centered text field] [+]
// ─────────────────────────────────────────────────────────────
class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.controller,
    required this.onIncrement,
    required this.onDecrement,
  });

  final TextEditingController controller;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepperButton(icon: Icons.remove, onTap: onDecrement),
        const SizedBox(width: 12),
        Expanded(
          child: CustomTextField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
        const SizedBox(width: 12),
        _StepperButton(icon: Icons.add, onTap: onIncrement),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          border: Border.all(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Icon(icon, size: 20, color: AppTheme.primaryColor),
      ),
    );
  }
}
