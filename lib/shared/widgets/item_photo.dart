import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../api/photo_api.dart';
import '../../theme/app_theme.dart';

/// An item or bill photo from nestiy.com. Downloaded once and kept on the phone, so lists
/// show it instantly next time. Pass the small copy ([ItemModel.listImageUrl]) in lists.
/// With [viewUrl], tapping opens the photo full screen (pinch to zoom).
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({
    super.key,
    required this.url,
    this.viewUrl,
    this.title,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
  });

  final String? url;
  final String? viewUrl;
  final String? title;
  final BoxFit fit;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return _placeholder();
    final image = CachedNetworkImage(
      imageUrl: u,
      httpHeaders: PhotoApi.headers,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => Container(color: AppTheme.greyTint2),
      errorWidget: (_, __, ___) => _placeholder(),
    );
    final v = viewUrl;
    if (v == null || v.isEmpty) return image;
    return GestureDetector(
      onTap: () => PhotoViewerPage.open(context, url: v, previewUrl: u, title: title),
      child: Hero(tag: 'photo-$v', child: image),
    );
  }

  Widget _placeholder() => Container(
    color: AppTheme.greyTint2,
    alignment: Alignment.center,
    child: Icon(placeholderIcon, color: AppTheme.greyTint1),
  );
}

/// The photo full screen on black: pinch or double-tap to zoom, swipe down or tap X to close.
/// Shows the small copy straight away while the sharp one loads.
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({super.key, required this.url, this.previewUrl, this.title});

  final String url;
  final String? previewUrl;
  final String? title;

  static Future<void> open(BuildContext context, {required String url, String? previewUrl, String? title}) {
    return Navigator.of(context).push(PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (_, __, ___) => PhotoViewerPage(url: url, previewUrl: previewUrl, title: title),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  final _zoom = TransformationController();
  TapDownDetails? _doubleTap;
  double _drag = 0;

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    if (_zoom.value != Matrix4.identity()) {
      _zoom.value = Matrix4.identity();
      return;
    }
    final p = _doubleTap?.localPosition ?? Offset.zero;
    _zoom.value = Matrix4.identity()
      ..translateByDouble(-p.dx * 1.5, -p.dy * 1.5, 0, 1)
      ..scaleByDouble(2.5, 2.5, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.previewUrl;
    final zoomed = _zoom.value != Matrix4.identity();
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: (1 - _drag.abs() / 400).clamp(0.3, 1.0)),
      body: Stack(
        children: [
          GestureDetector(
            onDoubleTapDown: (d) => _doubleTap = d,
            onDoubleTap: () => setState(_toggleZoom),
            onVerticalDragUpdate: zoomed ? null : (d) => setState(() => _drag += d.delta.dy),
            onVerticalDragEnd: zoomed
                ? null
                : (_) {
                    if (_drag.abs() > 120) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() => _drag = 0);
                    }
                  },
            child: Transform.translate(
              offset: Offset(0, _drag),
              child: InteractiveViewer(
                transformationController: _zoom,
                minScale: 1,
                maxScale: 5,
                onInteractionEnd: (_) => setState(() {}),
                child: Center(
                  child: Hero(
                    tag: 'photo-${widget.url}',
                    child: CachedNetworkImage(
                      imageUrl: widget.url,
                      httpHeaders: PhotoApi.headers,
                      fit: BoxFit.contain,
                      placeholder: (_, __) => preview == null
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : CachedNetworkImage(imageUrl: preview, httpHeaders: PhotoApi.headers, fit: BoxFit.contain),
                      errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                if (widget.title != null)
                  Expanded(
                    child: Text(
                      widget.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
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
