import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../constants/constants.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  CustomAppBar({
    this.title,
    super.key,
    this.toolbarHeight,
    this.bottom,
    this.elevation,
    this.leadingIcon,
    this.leadingOnTap,
    this.actionIcon,
    this.actionOnTap,
    this.secondaryActionIcon,
    this.secondaryActionOnTap,
    this.titleOnTap,
  }) : assert(elevation == null || elevation >= 0.0),
       preferredSize = _CustomAppBarSize(
         toolbarHeight,
         bottom?.preferredSize.height,
       );

  final double? toolbarHeight;
  final PreferredSizeWidget? bottom;
  final double? elevation;
  final String? title;
  final IconData? leadingIcon;
  final Function? leadingOnTap;
  final IconData? actionIcon;
  final Function? actionOnTap;
  // Optional second trailing icon, shown to the left of actionIcon —
  // e.g. finance_items_list_page.dart uses actionIcon for "edit group"
  // and this for "recurring rules".
  final IconData? secondaryActionIcon;
  final Function? secondaryActionOnTap;
  final Function? titleOnTap;
  @override
  final Size preferredSize;

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.backgroundColor,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 80,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: (widget.leadingIcon != null) ? true : false,
      title: widget.title != null
          ? InkWell(
              onTap: (widget.titleOnTap != null)
                  ? () => widget.titleOnTap!()
                  : null,
              child: Text(
                widget.title!,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  color: AppTheme.textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: AppTheme.dividerColor),
      ),
      leading: (widget.leadingIcon != null)
          ? Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppConstants.defaultPadding,
                    right: AppConstants.defaultPadding,
                  ),
                  child: InkWell(
                    onTap: () => widget.leadingOnTap!(),
                    child: Icon(widget.leadingIcon!, color: AppTheme.textColor),
                  ),
                ),
              ],
            )
          : const SizedBox(),
      actions: [
        if (widget.actionIcon != null || widget.secondaryActionIcon != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.secondaryActionIcon != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppConstants.defaultPadding,
                    right: AppConstants.defaultPadding,
                  ),
                  child: InkWell(
                    onTap: () => widget.secondaryActionOnTap!(),
                    child: Icon(
                      widget.secondaryActionIcon!,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              if (widget.actionIcon != null)
                Padding(
                  padding: EdgeInsets.only(
                    left: widget.secondaryActionIcon != null
                        ? 0
                        : AppConstants.defaultPadding,
                    right: AppConstants.defaultPadding,
                  ),
                  child: InkWell(
                    onTap: () => widget.actionOnTap!(),
                    child: Icon(
                      widget.actionIcon!,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _CustomAppBarSize extends Size {
  _CustomAppBarSize(this.toolbarHeight, this.bottomHeight)
    : super.fromHeight((toolbarHeight ?? kToolbarHeight) + (bottomHeight ?? 0));

  final double? toolbarHeight;
  final double? bottomHeight;
}
