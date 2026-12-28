import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models.dart';
import '../security/security_guard.dart';
import '../theme/app_theme.dart';

class AppIconMapper {
  AppIconMapper._();

  static IconData resolve(String name) {
    switch (name) {
      case 'local_shipping':
        return Icons.local_shipping_outlined;
      case 'verified_user':
        return Icons.verified_user_outlined;
      case 'verified':
        return Icons.verified_outlined;
      case 'eco':
        return Icons.eco_outlined;
      case 'support_agent':
        return Icons.support_agent_outlined;
      case 'precision_manufacturing':
        return Icons.precision_manufacturing_outlined;
      case 'layers':
        return Icons.layers_outlined;
      case 'water_drop':
        return Icons.water_drop_outlined;
      case 'workspace_premium':
        return Icons.workspace_premium_outlined;
      case 'calendar_today':
        return Icons.calendar_today_outlined;
      case 'star':
        return Icons.star_rounded;
      case 'check':
        return Icons.check_rounded;
      case 'inventory_2':
        return Icons.inventory_2_outlined;
      case 'photo_camera':
        return Icons.photo_camera_outlined;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'track_changes':
        return Icons.track_changes_outlined;
      case 'visibility':
        return Icons.visibility_outlined;
      case 'handshake':
        return Icons.handshake_outlined;
      case 'factory':
        return Icons.factory_outlined;
      case 'schedule':
        return Icons.schedule_outlined;
      case 'speed':
        return Icons.speed_outlined;
      case 'format_paint':
        return Icons.format_paint_outlined;
      case 'compress':
        return Icons.compress_outlined;
      case 'auto_awesome':
        return Icons.auto_awesome_outlined;
      case 'view_week':
        return Icons.view_week_outlined;
      case 'texture':
        return Icons.texture_outlined;
      case 'park':
        return Icons.park_outlined;
      case 'door_front':
        return Icons.door_front_door_outlined;
      case 'savings':
        return Icons.savings_outlined;
      case 'straighten':
        return Icons.straighten_outlined;
      case 'local_fire_department':
        return Icons.local_fire_department_outlined;
      case 'waves':
        return Icons.waves_outlined;
      case 'groups':
        return Icons.groups_outlined;
      case 'location_on':
        return Icons.location_on_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  static Color resolveColor(String? name) {
    switch (name) {
      case 'orange':
        return AppColors.brandOrange;
      case 'green':
        return AppColors.brandGreen;
      case 'white':
        return AppColors.textLight;
      case 'blue':
        return AppColors.badgeBlue;
      case 'slate':
        return AppColors.badgeSlate;
      default:
        return AppColors.brandGreen;
    }
  }
}

class UrlHelper {
  UrlHelper._();

  static Future<void> open(String rawUrl) async {
    final uri = SecurityGuard.parseSafeExternalUri(rawUrl);
    if (uri == null) return;
    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.brandName,
    required this.brandHighlight,
    required this.brandSubtitle,
    this.logoUrl,
    this.compact = false,
    this.height,
    this.onTap,
  });

  final String brandName;
  final String brandHighlight;
  final String brandSubtitle;
  final String? logoUrl;
  final bool compact;
  final double? height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final targetHeight = height ?? (compact ? 40.0 : 54.0);
    final Widget image = (logoUrl != null && logoUrl!.trim().isNotEmpty)
        ? Image.network(
            logoUrl!,
            height: targetHeight,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Image.asset(
              'assets/images/revanth_logo.png',
              height: targetHeight,
              fit: BoxFit.contain,
            ),
          )
        : Image.asset(
            'assets/images/revanth_logo.png',
            height: targetHeight,
            fit: BoxFit.contain,
          );

    if (onTap == null) return image;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: image),
    );
  }
}

class OrangeGradientButton extends StatefulWidget {
  const OrangeGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.borderRadius = 24,
    this.fontSize = 13.5,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final EdgeInsets padding;
  final double borderRadius;
  final double fontSize;
  final bool isLoading;
  final bool fullWidth;

  @override
  State<OrangeGradientButton> createState() => _OrangeGradientButtonState();
}

class _OrangeGradientButtonState extends State<OrangeGradientButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;
    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: disabled ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: widget.fullWidth ? double.infinity : null,
          padding: widget.padding,
          decoration: BoxDecoration(
            gradient: disabled
                ? const LinearGradient(colors: [Color(0xFF9E8A78), Color(0xFF8C7A6B)])
                : AppColors.orangeGradient,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _hovered && !disabled
                ? [
                    BoxShadow(
                      color: AppColors.brandOrange.withValues(alpha: 0.42),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.brandOrange.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (widget.leadingIcon != null) ...[
                Icon(widget.leadingIcon, size: 16, color: Colors.white),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.trailingIcon != null && !widget.isLoading) ...[
                const SizedBox(width: 8),
                Icon(widget.trailingIcon, size: 16, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DarkOutlineButton extends StatefulWidget {
  const DarkOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double borderRadius;
  final EdgeInsets padding;

  @override
  State<DarkOutlineButton> createState() => _DarkOutlineButtonState();
}

class _DarkOutlineButtonState extends State<DarkOutlineButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: _hovered
                  ? Colors.white.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.32),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leadingIcon != null) ...[
                Icon(widget.leadingIcon, size: 16, color: Colors.white),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.trailingIcon, size: 16, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    final isAsset = trimmed.startsWith('assets/');

    Widget buildFallback() => Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2A2118), Color(0xFF4A3724)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.layers_outlined,
              color: AppColors.brandOrangeLight,
              size: 28,
            ),
          ),
        );

    final Widget widget = trimmed.isEmpty
        ? buildFallback()
        : isAsset
            ? Image.asset(
                trimmed,
                width: width,
                height: height,
                fit: fit,
                errorBuilder: (_, _, _) => buildFallback(),
              )
            : Image.network(
                trimmed,
                width: width,
                height: height,
                fit: fit,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    width: width,
                    height: height,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF2B241D), Color(0xFF3E3125)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brandOrange,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (_, _, _) => buildFallback(),
              );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: widget);
    }
    return widget;
  }
}

class CenteredContainer extends StatelessWidget {
  const CenteredContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.maxWidth = AppTheme.maxContentWidth,
  });

  final Widget child;
  final EdgeInsets padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class PageHeroBanner extends StatelessWidget {
  const PageHeroBanner({
    super.key,
    required this.hero,
    required this.onNavigate,
    this.rightWidget,
    this.bottomStrip,
    this.minHeight = 250,
  });

  final PageHero hero;
  final ValueChanged<String> onNavigate;
  final Widget? rightWidget;
  final Widget? bottomStrip;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: const BoxDecoration(color: AppColors.darkBg),
      child: Stack(
        children: [
          Positioned.fill(
            child: NetworkPhoto(url: hero.backgroundImageUrl, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFA0C0C0C),
                    Color(0xE811100E),
                    Color(0x6E16120D),
                    Color(0x4D100E0C),
                  ],
                  stops: [0.0, 0.38, 0.72, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          CenteredContainer(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 18 : 28,
              vertical: isCompact ? 32 : 44,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCompact)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLeftColumn(isCompact),
                      if (rightWidget != null) ...[
                        const SizedBox(height: 22),
                        rightWidget!,
                      ],
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: _buildLeftColumn(isCompact)),
                      if (rightWidget != null) ...[
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 5,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: rightWidget!,
                          ),
                        ),
                      ],
                    ],
                  ),
                if (bottomStrip != null) ...[
                  const SizedBox(height: 22),
                  bottomStrip!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(bool isCompact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hero.eyebrow != null && hero.eyebrow!.isNotEmpty) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hero.eyebrow!,
                style: const TextStyle(
                  color: AppColors.brandOrangeLight,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 1.5,
                color: AppColors.brandOrange.withValues(alpha: 0.6),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: isCompact ? 32 : 44,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.6,
            ),
            children: [
              TextSpan(
                text: hero.titleWhite,
                style: const TextStyle(color: Colors.white),
              ),
              if (hero.titleGreen != null && hero.titleGreen!.isNotEmpty)
                TextSpan(
                  text: ' ${hero.titleGreen}',
                  style: const TextStyle(color: AppColors.brandGreen),
                ),
              if (hero.titleOrange != null && hero.titleOrange!.isNotEmpty)
                TextSpan(
                  text: ' ${hero.titleOrange}',
                  style: const TextStyle(color: AppColors.brandOrange),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Text(
            hero.subtitle,
            style: const TextStyle(
              color: Color(0xFFDAD5CE),
              fontSize: 14.5,
              height: 1.55,
            ),
          ),
        ),
        if ((hero.primaryCtaLabel != null && hero.primaryCtaLabel!.isNotEmpty) ||
            (hero.secondaryCtaLabel != null &&
                hero.secondaryCtaLabel!.isNotEmpty)) ...[
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (hero.primaryCtaLabel != null &&
                  hero.primaryCtaLabel!.isNotEmpty)
                OrangeGradientButton(
                  label: hero.primaryCtaLabel!,
                  trailingIcon: Icons.arrow_forward_rounded,
                  borderRadius: 8,
                  onPressed: () => onNavigate(hero.primaryCtaRoute ?? '/products'),
                ),
              if (hero.secondaryCtaLabel != null &&
                  hero.secondaryCtaLabel!.isNotEmpty)
                DarkOutlineButton(
                  label: hero.secondaryCtaLabel!,
                  leadingIcon: Icons.play_circle_outline_rounded,
                  borderRadius: 8,
                  onPressed: () =>
                      onNavigate(hero.secondaryCtaRoute ?? '/manufacturing'),
                ),
            ],
          ),
        ],
        if (hero.breadcrumb != null && hero.breadcrumb!.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_outlined, size: 14, color: AppColors.textLightMuted),
              const SizedBox(width: 6),
              Text(
                hero.breadcrumb!,
                style: const TextStyle(
                  color: AppColors.brandOrangeLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class BrandedSplashScreen extends StatefulWidget {
  const BrandedSplashScreen({super.key});

  @override
  State<BrandedSplashScreen> createState() => _BrandedSplashScreenState();
}

class _BrandedSplashScreenState extends State<BrandedSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.94, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF1F1B16), Color(0xFF141414)],
            radius: 0.75,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _pulse,
                child: Image.asset(
                  'assets/images/revanth_logo.png',
                  height: 86,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Color(0x22FFFFFF),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.brandOrange),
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

class SupabaseErrorView extends StatelessWidget {
  const SupabaseErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.dark = false,
  });

  final Object error;
  final VoidCallback onRetry;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final textColor = dark ? Colors.white : AppColors.textDark;
    final subColor = dark ? AppColors.textLightMuted : AppColors.textBody;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: dark ? AppColors.darkSurface : AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dark ? AppColors.darkBorder : AppColors.cardBorder,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/revanth_logo.png',
                height: 62,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              Text(
                'Unable to Load Right Now',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please check your internet connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: subColor, fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 22),
              OrangeGradientButton(
                label: 'Try Again',
                leadingIcon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
