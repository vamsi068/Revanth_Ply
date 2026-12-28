import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/enquiry_dialog.dart';
import '../widgets/shared_components.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.bundle,
    required this.onNavigate,
    required this.onSelectProductCategory,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onSelectProductCategory;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;
    final hero = bundle.heroFor('home');
    final featured = bundle.products.where((p) => p.isFeatured).take(4).toList();
    final stats = bundle.statsFor('about');
    final stages = bundle.manufacturingStages;
    final galleryPreview = bundle.galleryItems.take(4).toList();
    final promise = bundle.aboutSections['promise'];

    return Column(
      children: [
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 390,
            onNavigate: onNavigate,
            rightWidget: hero.highlights.isNotEmpty
                ? Container(
                    constraints: const BoxConstraints(maxWidth: 380),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.48),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hero.insetImageUrl != null &&
                            hero.insetImageUrl!.isNotEmpty) ...[
                          NetworkPhoto(
                            url: hero.insetImageUrl!,
                            height: 120,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 16),
                        ],
                        for (int i = 0; i < hero.highlights.length; i++) ...[
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.brandGreen.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  AppIconMapper.resolve(hero.highlights[i].icon),
                                  color: AppColors.brandGreen,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hero.highlights[i].title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    if (hero.highlights[i].subtitle.isNotEmpty)
                                      Text(
                                        hero.highlights[i].subtitle,
                                        style: const TextStyle(
                                          color: AppColors.textLightMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (i != hero.highlights.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  )
                : null,
          ),

            // Featured Products Section
            CenteredContainer(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'OUR SIGNATURE RANGE',
                              style: TextStyle(
                                color: AppColors.brandOrange,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                                children: [
                                  TextSpan(text: 'Engineered '),
                                  TextSpan(
                                    text: 'Plywood & Panels',
                                    style: TextStyle(color: AppColors.brandGreen),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isCompact)
                        OrangeGradientButton(
                          label: 'View All Products',
                          trailingIcon: Icons.arrow_forward_rounded,
                          borderRadius: 8,
                          onPressed: () => onNavigate('/products'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: featured.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: width >= 1050 ? 4 : (width >= 640 ? 2 : 1),
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                      childAspectRatio: width >= 1050 ? 0.86 : 1.05,
                    ),
                    itemBuilder: (ctx, i) {
                      final p = featured[i];
                      return _HomeProductCard(
                        product: p,
                        onTap: () => onSelectProductCategory(p.category),
                        onEnquire: () => showQuickEnquiryDialog(
                          context,
                          shell: bundle.shell,
                          preselectedProduct: p.name,
                          sourcePage: 'home',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Dark Stats Strip
            if (stats.isNotEmpty)
              Container(
                width: double.infinity,
                color: AppColors.darkBg,
                child: CenteredContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
                  child: Wrap(
                    alignment: WrapAlignment.spaceAround,
                    spacing: 28,
                    runSpacing: 20,
                    children: stats.map((stat) {
                      return SizedBox(
                        width: 190,
                        child: Column(
                          children: [
                            Text(
                              stat.valueText,
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: AppIconMapper.resolveColor(stat.accentColor),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stat.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (stat.subtitle != null && stat.subtitle!.isNotEmpty)
                              Text(
                                stat.subtitle!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textLightMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

            // Manufacturing Process Snapshot
            if (stages.isNotEmpty)
              CenteredContainer(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
                child: Column(
                  children: [
                    const Text(
                      'PRECISION AT EVERY STAGE',
                      style: TextStyle(
                        color: AppColors.brandOrange,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                        children: [
                          TextSpan(text: 'From Raw Timber To '),
                          TextSpan(
                            text: 'Certified Ply',
                            style: TextStyle(color: AppColors.brandGreen),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      alignment: WrapAlignment.center,
                      children: stages.take(4).map((stage) {
                        return Container(
                          width: isCompact ? double.infinity : 290,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  NetworkPhoto(
                                    url: stage.imageUrl,
                                    height: 130,
                                    width: double.infinity,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: CircleAvatar(
                                      radius: 14,
                                      backgroundColor: AppColors.brandOrange,
                                      child: Text(
                                        '${stage.stepNumber}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                stage.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                stage.description,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textBody,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    OrangeGradientButton(
                      label: 'Explore Full 7-Step Process',
                      trailingIcon: Icons.arrow_forward_rounded,
                      borderRadius: 8,
                      onPressed: () => onNavigate('/manufacturing'),
                    ),
                  ],
                ),
              ),

            // Gallery Snapshot
            if (galleryPreview.isNotEmpty)
              Container(
                width: double.infinity,
                color: Colors.white,
                child: CenteredContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'INSIDE OUR FACTORY',
                                  style: TextStyle(
                                    color: AppColors.brandOrange,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Factory & Spaces Gallery',
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => onNavigate('/gallery'),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.brandOrange,
                              size: 18,
                            ),
                            label: const Text(
                              'View Full Gallery',
                              style: TextStyle(
                                color: AppColors.brandOrange,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: galleryPreview.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: width >= 960 ? 4 : (width >= 600 ? 2 : 1),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.45,
                        ),
                        itemBuilder: (ctx, i) {
                          final g = galleryPreview[i];
                          return GestureDetector(
                            onTap: () => onNavigate('/gallery'),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  NetworkPhoto(url: g.imageUrl),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.78),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 12,
                                    right: 12,
                                    bottom: 12,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          g.category.toUpperCase(),
                                          style: const TextStyle(
                                            color: AppColors.brandOrangeLight,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                        Text(
                                          g.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

            // Bottom CTA Banner
            if (promise != null)
              Container(
                width: double.infinity,
                color: AppColors.darkBg,
                child: Stack(
                  children: [
                    if (promise.imageUrl != null)
                      Positioned.fill(
                        child: NetworkPhoto(url: promise.imageUrl!),
                      ),
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.72),
                      ),
                    ),
                    CenteredContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 42,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        runSpacing: 18,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 640),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  promise.eyebrow ?? '',
                                  style: const TextStyle(
                                    color: AppColors.brandOrangeLight,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  promise.title,
                                  style: const TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (promise.subtitle != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    promise.subtitle!,
                                    style: const TextStyle(
                                      color: AppColors.textLightMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              OrangeGradientButton(
                                label: 'Check Price List',
                                trailingIcon: Icons.arrow_forward_rounded,
                                borderRadius: 8,
                                onPressed: () => onNavigate('/price-list'),
                              ),
                              DarkOutlineButton(
                                label: 'Contact Our Team',
                                borderRadius: 8,
                                onPressed: () => onNavigate('/contact'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ],
    );
  }
}

class _HomeProductCard extends StatelessWidget {
  const _HomeProductCard({
    required this.product,
    required this.onTap,
    required this.onEnquire,
  });

  final ProductItem product;
  final VoidCallback onTap;
  final VoidCallback onEnquire;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 52,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: onTap,
                  child: NetworkPhoto(
                    url: product.imageUrl,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                  ),
                ),
                if (product.badgeLabel != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppIconMapper.resolveColor(product.badgeColor),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.badgeLabel!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 48,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.shortTagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        AppIconMapper.resolve(product.highlightIcon),
                        size: 14,
                        color: AppColors.brandGreen,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          product.highlightText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textBody,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Divider(height: 14, color: AppColors.divider),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '₹ ${product.pricePerSqft.toStringAsFixed(0)} ',
                              style: const TextStyle(
                                color: AppColors.brandOrangeDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            TextSpan(
                              text: product.priceUnit,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: onEnquire,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandOrange.withValues(alpha: 0.6),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: AppColors.brandOrange,
                            ),
                          ),
                        ),
                      ),
                    ],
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


