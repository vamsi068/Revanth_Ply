import 'dart:ui_web' as ui_web;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;
import '../security/security_guard.dart';
import '../theme/app_theme.dart';

class GoogleMapEmbed extends StatefulWidget {
  const GoogleMapEmbed({
    super.key,
    required this.embedUrl,
    required this.directionsUrl,
    required this.brandLabel,
    required this.title,
  });

  final String embedUrl;
  final String directionsUrl;
  final String brandLabel;
  final String title;

  @override
  State<GoogleMapEmbed> createState() => _GoogleMapEmbedState();
}

class _GoogleMapEmbedState extends State<GoogleMapEmbed> {
  static final Set<String> _registeredViews = {};
  late final String _viewType;
  late final String? _safeEmbedUrl;
  late final String? _safeDirectionsUrl;

  @override
  void initState() {
    super.initState();
    _safeEmbedUrl = SecurityGuard.sanitizeMapEmbedUrl(widget.embedUrl);
    _safeDirectionsUrl =
        SecurityGuard.parseSafeExternalUri(widget.directionsUrl)?.toString();
    _viewType =
        'revanth-gmap-${widget.embedUrl.hashCode}-${widget.directionsUrl.hashCode}';

    if (_safeEmbedUrl != null && !_registeredViews.contains(_viewType)) {
      _registeredViews.add(_viewType);
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
        final wrapper = web.HTMLDivElement()
          ..style.position = 'relative'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.overflow = 'hidden';

        // Shift iframe symmetrically vertically to hide Google's entire top-left
        // place/rating/Open-in-Maps card & bottom controls while keeping pin centered.
        final iframe = web.HTMLIFrameElement()
          ..src = _safeEmbedUrl
          ..title = widget.title
          ..style.position = 'absolute'
          ..style.top = '-175px'
          ..style.left = '0'
          ..style.width = '100%'
          ..style.height = 'calc(100% + 350px)'
          ..style.border = '0'
          ..loading = 'lazy'
          ..referrerPolicy = 'strict-origin-when-cross-origin'
          ..allowFullscreen = true;
        wrapper.appendChild(iframe);

        if (_safeDirectionsUrl != null) {
          final link = web.HTMLAnchorElement()
            ..href = _safeDirectionsUrl
            ..target = '_blank'
            ..rel = 'noopener noreferrer'
            ..style.position = 'absolute'
            ..style.left = '14px'
            ..style.bottom = '14px'
            ..style.zIndex = '10'
            ..style.display = 'inline-flex'
            ..style.alignItems = 'center'
            ..style.gap = '10px'
            ..style.padding = '10px 15px'
            ..style.backgroundColor = '#FFFFFF'
            ..style.borderRadius = '10px'
            ..style.boxShadow = '0 4px 14px rgba(0, 0, 0, 0.20)'
            ..style.textDecoration = 'none'
            ..style.fontFamily = 'Inter, sans-serif'
            ..style.cursor = 'pointer';

          final iconBox = web.HTMLSpanElement()
            ..textContent = '➔'
            ..style.display = 'inline-flex'
            ..style.alignItems = 'center'
            ..style.justifyContent = 'center'
            ..style.width = '28px'
            ..style.height = '28px'
            ..style.borderRadius = '7px'
            ..style.backgroundColor = '#EB7A1C'
            ..style.color = '#FFFFFF'
            ..style.fontSize = '14px'
            ..style.fontWeight = '700';

          final textWrap = web.HTMLSpanElement()
            ..style.display = 'flex'
            ..style.flexDirection = 'column'
            ..style.lineHeight = '1.25';

          final titleSpan = web.HTMLSpanElement()
            ..textContent = widget.brandLabel
            ..style.color = '#1D1D1D'
            ..style.fontSize = '13px'
            ..style.fontWeight = '800';

          final subSpan = web.HTMLSpanElement()
            ..textContent = 'Open in Google Maps →'
            ..style.color = '#1A73E8'
            ..style.fontSize = '11.5px'
            ..style.fontWeight = '700';

          textWrap.appendChild(titleSpan);
          textWrap.appendChild(subSpan);
          link.appendChild(iconBox);
          link.appendChild(textWrap);
          wrapper.appendChild(link);
        }

        return wrapper;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_safeEmbedUrl == null) {
      return Container(
        color: const Color(0xFFEDEBE4),
        alignment: Alignment.center,
        child: const Text(
          'Map preview unavailable',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    return HtmlElementView(viewType: _viewType);
  }
}
