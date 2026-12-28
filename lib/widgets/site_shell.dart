import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import 'enquiry_dialog.dart';
import 'shared_components.dart';

class SiteShell extends StatelessWidget {
  const SiteShell({
    super.key,
    required this.shell,
    required this.currentRoute,
    required this.onNavigate,
    required this.onSelectProductCategory,
    required this.body,
    required this.scrollController,
  });

  final SiteShellData shell;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSelectProductCategory;
  final Widget body;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 1040;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      endDrawer: isMobile
          ? _MobileNavDrawer(
              shell: shell,
              currentRoute: currentRoute,
              onNavigate: (route) {
                Navigator.of(context).pop();
                onNavigate(route);
              },
            )
          : null,
      body: Column(
        children: [
          SiteHeader(
            shell: shell,
            currentRoute: currentRoute,
            onNavigate: onNavigate,
            isMobile: isMobile,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                children: [
                  body,
                  SiteFooter(
                    shell: shell,
                    currentRoute: currentRoute,
                    onNavigate: onNavigate,
                    onSelectProductCategory: onSelectProductCategory,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.shell,
    required this.currentRoute,
    required this.onNavigate,
    required this.isMobile,
  });

  final SiteShellData shell;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showPhone = width >= 1400;
    final tightDesktop = width < 1220;
    final settings = shell.settings;
    final navItems = shell.headerNavItems;

    return Container(
      height: 76,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.darkBg,
        border: Border(
          bottom: BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: CenteredContainer(
        maxWidth: 1360,
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
        child: Row(
          children: [
            BrandLogo(
              brandName: settings.brandName,
              brandHighlight: settings.brandHighlight,
              brandSubtitle: settings.brandSubtitle,
              logoUrl: settings.logoUrl,
              compact: isMobile,
              height: isMobile ? 42 : 52,
              onTap: () => onNavigate('/'),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 18),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < navItems.length; i++) ...[
                          _HeaderNavLink(
                            label: navItems[i].label,
                            active: currentRoute == navItems[i].route,
                            fontSize: tightDesktop ? 12.5 : 13.5,
                            onTap: () => onNavigate(navItems[i].route),
                          ),
                          if (i != navItems.length - 1)
                            Container(
                              width: 1,
                              height: 12,
                              margin: EdgeInsets.symmetric(
                                horizontal: tightDesktop ? 8 : 11,
                              ),
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              if (showPhone) ...[
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => UrlHelper.open(
                      'tel:${settings.phonePrimary.replaceAll(' ', '')}',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.phone_in_talk_rounded,
                            size: 13.5,
                            color: AppColors.brandOrangeLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            settings.phonePrimary,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              OrangeGradientButton(
                label: settings.headerCtaLabel,
                leadingIcon: Icons.phone_in_talk_rounded,
                trailingIcon: Icons.arrow_forward_rounded,
                padding: EdgeInsets.symmetric(
                  horizontal: tightDesktop ? 14 : 17,
                  vertical: 10,
                ),
                fontSize: 12.5,
                onPressed: () => showQuickEnquiryDialog(
                  context,
                  shell: shell,
                  sourcePage: currentRoute,
                ),
              ),
            ] else ...[
              const Spacer(),
              OrangeGradientButton(
                label: settings.headerCtaLabel,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                fontSize: 12,
                onPressed: () => showQuickEnquiryDialog(
                  context,
                  shell: shell,
                  sourcePage: currentRoute,
                ),
              ),
              const SizedBox(width: 8),
              Builder(
                builder: (ctx) => IconButton(
                  onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeaderNavLink extends StatefulWidget {
  const _HeaderNavLink({
    required this.label,
    required this.active,
    required this.onTap,
    this.fontSize = 13.5,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final double fontSize;

  @override
  State<_HeaderNavLink> createState() => _HeaderNavLinkState();
}

class _HeaderNavLinkState extends State<_HeaderNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.active
                    ? AppColors.brandOrange
                    : Colors.transparent,
                width: 2.2,
              ),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.active
                  ? AppColors.brandOrangeLight
                  : (highlighted ? Colors.white : const Color(0xFFE0DDD8)),
              fontSize: widget.fontSize,
              fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavDrawer extends StatelessWidget {
  const _MobileNavDrawer({
    required this.shell,
    required this.currentRoute,
    required this.onNavigate,
  });

  final SiteShellData shell;
  final String currentRoute;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final settings = shell.settings;
    return Drawer(
      backgroundColor: AppColors.darkBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: BrandLogo(
                brandName: settings.brandName,
                brandHighlight: settings.brandHighlight,
                brandSubtitle: settings.brandSubtitle,
                logoUrl: settings.logoUrl,
                compact: true,
                height: 44,
              ),
            ),
            const Divider(color: AppColors.darkBorder),
            Expanded(
              child: ListView(
                children: shell.headerNavItems.map((item) {
                  final active = item.route == currentRoute;
                  return ListTile(
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: active ? AppColors.brandOrangeLight : Colors.white,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: active
                        ? const Icon(
                            Icons.arrow_right_rounded,
                            color: AppColors.brandOrange,
                          )
                        : null,
                    onTap: () => onNavigate(item.route),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    settings.phonePrimary,
                    style: const TextStyle(
                      color: AppColors.brandOrangeLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    settings.emailPrimary,
                    style: const TextStyle(
                      color: AppColors.textLightMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({
    super.key,
    required this.shell,
    required this.currentRoute,
    required this.onNavigate,
    required this.onSelectProductCategory,
  });

  final SiteShellData shell;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSelectProductCategory;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final settings = shell.settings;

    return Column(
      children: [
        // 1. Shared Trust Strip above Footer (Consistent across ALL pages)
        if (shell.footerTrustBadges.isNotEmpty)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.divider),
                bottom: BorderSide(color: AppColors.divider),
              ),
            ),
            child: CenteredContainer(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: isCompact
                  ? Wrap(
                      spacing: 20,
                      runSpacing: 16,
                      alignment: WrapAlignment.spaceEvenly,
                      children: shell.footerTrustBadges
                          .map((b) => _TrustStripItem(badge: b))
                          .toList(),
                    )
                  : Row(
                      children: [
                        for (int i = 0; i < shell.footerTrustBadges.length; i++) ...[
                          Expanded(
                            child: Center(
                              child: _TrustStripItem(
                                badge: shell.footerTrustBadges[i],
                              ),
                            ),
                          ),
                          if (i != shell.footerTrustBadges.length - 1)
                            Container(
                              width: 1,
                              height: 36,
                              color: AppColors.divider,
                            ),
                        ],
                      ],
                    ),
            ),
          ),

        // 2. Main Dark Footer (5-column layout matching uploaded design)
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.darkBg,
            gradient: LinearGradient(
              colors: [Color(0xFF141414), Color(0xFF1B1612)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: CenteredContainer(
            maxWidth: 1320,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 20 : 28,
              vertical: 42,
            ),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BrandFooterCol(settings: settings, onNavigate: onNavigate),
                      const SizedBox(height: 28),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _QuickLinksCol(
                              items: shell.footerNavItems,
                              currentRoute: currentRoute,
                              onNavigate: onNavigate,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _FooterProductsCol(
                              products: shell.footerProducts,
                              onSelectCategory: onSelectProductCategory,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      _ContactFooterCol(settings: settings),
                      const SizedBox(height: 24),
                      _CertificationFooterCard(settings: settings),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 24,
                        child: _BrandFooterCol(
                          settings: settings,
                          onNavigate: onNavigate,
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 15,
                        child: _QuickLinksCol(
                          items: shell.footerNavItems,
                          currentRoute: currentRoute,
                          onNavigate: onNavigate,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 16,
                        child: _FooterProductsCol(
                          products: shell.footerProducts,
                          onSelectCategory: onSelectProductCategory,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 24,
                        child: _ContactFooterCol(settings: settings),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 21,
                        child: _CertificationFooterCard(settings: settings),
                      ),
                    ],
                  ),
          ),
        ),

        // 3. Bottom Copyright Bar
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.footerBottomBg,
            border: Border(top: BorderSide(color: AppColors.darkBorder)),
          ),
          child: CenteredContainer(
            maxWidth: 1320,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  settings.copyrightText,
                  style: const TextStyle(
                    color: AppColors.textLightMuted,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  settings.motto,
                  style: const TextStyle(
                    color: AppColors.textLightMuted,
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  settings.madeInText,
                  style: const TextStyle(
                    color: AppColors.brandOrangeLight,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CertificationFooterCard extends StatelessWidget {
  const _CertificationFooterCard({required this.settings});

  final SiteSettings settings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.brandGreen,
            size: 22,
          ),
          const SizedBox(height: 12),
          Text(
            settings.motto,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          if (settings.certificationText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              settings.certificationText,
              style: const TextStyle(
                color: AppColors.textLightMuted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrustStripItem extends StatelessWidget {
  const _TrustStripItem({required this.badge});

  final TrustBadge badge;

  @override
  Widget build(BuildContext context) {
    final color = AppIconMapper.resolveColor(badge.accentColor);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIconMapper.resolve(badge.iconName), color: color, size: 28),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              badge.title,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (badge.subtitle != null && badge.subtitle!.isNotEmpty)
              Text(
                badge.subtitle!,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BrandFooterCol extends StatelessWidget {
  const _BrandFooterCol({required this.settings, required this.onNavigate});

  final SiteSettings settings;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandLogo(
          brandName: settings.brandName,
          brandHighlight: settings.brandHighlight,
          brandSubtitle: settings.brandSubtitle,
          logoUrl: settings.logoUrl,
          height: 54,
          onTap: () => onNavigate('/'),
        ),
        const SizedBox(height: 14),
        Text(
          settings.tagline,
          style: const TextStyle(
            color: AppColors.textLightMuted,
            fontSize: 13,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            if (settings.socialFacebook != null)
              _SocialIconButton(
                icon: Icons.facebook_rounded,
                url: settings.socialFacebook!,
              ),
            if (settings.socialInstagram != null)
              _SocialIconButton(
                icon: Icons.camera_alt_outlined,
                url: settings.socialInstagram!,
              ),
            if (settings.socialLinkedin != null)
              _SocialIconButton(
                icon: Icons.business_center_outlined,
                url: settings.socialLinkedin!,
              ),
            if (settings.socialYoutube != null)
              _SocialIconButton(
                icon: Icons.play_arrow_rounded,
                url: settings.socialYoutube!,
              ),
          ],
        ),
      ],
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({required this.icon, required this.url});

  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => UrlHelper.open(url),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _QuickLinksCol extends StatelessWidget {
  const _QuickLinksCol({
    required this.items,
    required this.currentRoute,
    required this.onNavigate,
  });

  final List<NavItem> items;
  final String currentRoute;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Links',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onNavigate(item.route),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                      color: item.route == currentRoute
                          ? AppColors.brandOrange
                          : AppColors.brandOrange.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.label,
                      style: TextStyle(
                        color: item.route == currentRoute
                            ? AppColors.brandOrangeLight
                            : AppColors.textLightMuted,
                        fontSize: 13,
                        fontWeight: item.route == currentRoute
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FooterProductsCol extends StatelessWidget {
  const _FooterProductsCol({
    required this.products,
    required this.onSelectCategory,
  });

  final List<ProductItem> products;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Our Products',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        for (final product in products)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onSelectCategory(product.category),
                child: Text(
                  product.name,
                  style: const TextStyle(
                    color: AppColors.textLightMuted,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ContactFooterCol extends StatelessWidget {
  const _ContactFooterCol({required this.settings});

  final SiteSettings settings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Us',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        _FooterContactRow(
          icon: Icons.location_on_outlined,
          iconColor: AppColors.brandOrange,
          text: '${settings.addressLine1}\n${settings.addressLine2}',
          onTap: () => UrlHelper.open(settings.mapDirectionsUrl),
        ),
        const SizedBox(height: 10),
        _FooterContactRow(
          icon: Icons.phone_outlined,
          iconColor: AppColors.brandGreen,
          text: settings.phonePrimary,
          onTap: () => UrlHelper.open(
            'tel:${settings.phonePrimary.replaceAll(' ', '')}',
          ),
        ),
        const SizedBox(height: 10),
        _FooterContactRow(
          icon: Icons.email_outlined,
          iconColor: AppColors.brandGreen,
          text: settings.emailPrimary,
          onTap: () => UrlHelper.open('mailto:${settings.emailPrimary}'),
        ),
        const SizedBox(height: 10),
        _FooterContactRow(
          icon: Icons.schedule_outlined,
          iconColor: AppColors.brandOrange,
          text: settings.workingHours,
        ),
      ],
    );
  }
}

class _FooterContactRow extends StatelessWidget {
  const _FooterContactRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textLightMuted,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: row),
    );
  }
}
