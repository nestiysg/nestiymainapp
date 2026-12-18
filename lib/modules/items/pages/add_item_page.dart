import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../shared/constants/app_constants.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_searchable_dropdown_field.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../theme/app_theme.dart';
import '../../groups/models/group_model.dart';
import '../controllers/add_item_controller.dart';
import '../widgets/item_image_picker_card.dart';
import '../widgets/qr_management_card.dart';
import '../../../shared/widgets/nestiy.dart';
import '../../../shared/widgets/glass_background.dart';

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
        body: GlassBackground(
          child: Form(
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
                              'When it’s not available any more, I’ll put it on your shopping list. Save its '
                              'QR code and stick it on the shelf, then scan it to mark it in a second.',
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
                  decoration: const BoxDecoration(),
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
