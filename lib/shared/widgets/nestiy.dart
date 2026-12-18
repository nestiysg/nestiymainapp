import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_theme.dart';
import '../services/tips_service.dart';
import '../../shared/widgets/custom_button.dart';

/// Poses of Nestiy, the Nestiy character this app shows (owner's decision,
/// Nov 2026): 512 px copies of brand/eggi/webp in the website repo.
/// The earlier character's images stay in assets/nestiy/ but aren't bundled.
enum NestiyPose {
  front,
  hello,
  thinking,
  idea,
  celebrate,
  oops,
  sleeping,
  pointing,
  talking,
  wink,
  flying,
  working;

  String get asset => 'assets/eggi/$name.webp';
}

/// Nestiy in a pose. [float] adds a gentle hover (off when the phone asks
/// for reduced motion).
class NestiyImage extends StatefulWidget {
  const NestiyImage(this.pose, {super.key, this.size = standardSize, this.float = false});

  /// Nestiy is the same size on every screen (owner, Nov 2026); the pose images are made with the
  /// same face size too.
  static const double standardSize = 96;

  final NestiyPose pose;
  final double size;
  final bool float;

  @override
  State<NestiyImage> createState() => _NestiyImageState();
}

class _NestiyImageState extends State<NestiyImage> with SingleTickerProviderStateMixin {
  AnimationController? _hover;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.float && !MediaQuery.of(context).disableAnimations;
    if (animate && _hover == null) {
      _hover = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
    } else if (!animate && _hover != null) {
      _hover!.dispose();
      _hover = null;
    }
  }

  @override
  void dispose() {
    _hover?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.pose.asset,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      semanticLabel: 'Nestiy',
    );
    final hover = _hover;
    if (hover == null) return image;
    return AnimatedBuilder(
      animation: hover,
      builder: (context, child) => Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(hover.value)), child: child),
      child: image,
    );
  }
}

/// A friendly tip from Nestiy at the top of a screen. Closing it hides it
/// for good (Settings → "Show Nestiy's tips again" brings them back).
class NestiyTip extends StatelessWidget {
  const NestiyTip({
    super.key,
    required this.id,
    required this.message,
    this.title,
    this.pose = NestiyPose.idea,
    this.margin = const EdgeInsets.fromLTRB(16, 12, 16, 4),
    this.actionLabel,
    this.onAction,
  });

  final String id;
  final String? title;
  final String message;
  final NestiyPose pose;
  final EdgeInsetsGeometry margin;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tips = Get.find<TipsService>();
    return Obx(() {
      if (!tips.isVisible(id)) return const SizedBox.shrink();
      return Padding(
        padding: margin,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.soft(AppTheme.primaryColor, 0.10),
            borderRadius: BorderRadius.circular(16),
            border: GlassRim(dark: AppTheme.isDark), // Glass theme: tinted notice, glass rim
          ),
          padding: const EdgeInsets.fromLTRB(6, 8, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NestiyImage(pose),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? 'Tip from Nestiy',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textColor),
                      ),
                      const SizedBox(height: 3),
                      Text(message, style: TextStyle(fontSize: 13, height: 1.4, color: AppTheme.greyColor)),
                      if (actionLabel != null && onAction != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: GestureDetector(
                            onTap: onAction,
                            child: Text(
                              actionLabel!,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Got it',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: AppTheme.greyTint1),
                onPressed: () => tips.dismiss(id),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Nestiy with a short message, for empty lists, loading and problems.
class NestiyMessage extends StatelessWidget {
  const NestiyMessage({
    super.key,
    required this.pose,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.size = NestiyImage.standardSize,
    this.loading = false,
  });

  final NestiyPose pose;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double size;

  /// Shows a small progress bar under the message.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NestiyImage(pose, float: true),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textColor),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.45, color: AppTheme.greyColor),
              ),
            ],
            if (loading) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: 140,
                child: LinearProgressIndicator(
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(4),
                  color: AppTheme.primaryColor,
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              CustomButton(label: actionLabel!, height: 52, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
