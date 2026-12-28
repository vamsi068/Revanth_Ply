import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_components.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _selectedCategory = 'All';
  final _searchCtrl = TextEditingController();
  bool _compactGrid = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openLightbox(List<GalleryItem> list, int initialIndex) {
    int idx = initialIndex;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final item = list[idx];
          return Dialog(
            backgroundColor: AppColors.darkSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: NetworkPhoto(
                          url: item.imageUrl,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(14),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withValues(alpha: 0.65),
                          child: IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ),
                      if (list.length > 1) ...[
                        Positioned(
                          left: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: CircleAvatar(
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.6),
                              child: IconButton(
                                onPressed: () => setDialogState(() {
                                  idx = (idx - 1 + list.length) % list.length;
                                }),
                                icon: const Icon(Icons.chevron_left,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: CircleAvatar(
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.6),
                              child: IconButton(
                                onPressed: () => setDialogState(() {
                                  idx = (idx + 1) % list.length;
                                }),
                                icon: const Icon(Icons.chevron_right,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.category.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.brandOrangeLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description ?? item.subtitle,
                                style: const TextStyle(
                                  color: AppColors.textLightMuted,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${idx + 1} / ${list.length}',
                          style: const TextStyle(
                            color: AppColors.textLightMuted,
                            fontWeight: FontWeight.w600,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final hero = widget.bundle.heroFor('gallery');
    final items = widget.bundle.galleryItems;
    final ctaBadges = widget.bundle.badgesFor('gallery_cta');
    final categories = [
      'All',
      ...items.map((e) => e.category).toSet(),
    ];
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = items.where((item) {
      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${item.title} ${item.subtitle} ${item.category} ${item.description ?? ''}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final cols = width >= 1120
        ? (_compactGrid ? 3 : 4)
        : (width >= 760 ? 2 : 1);
    final cta = widget.bundle.aboutSections['gallery_cta'];

    return Column(
      children: [
        // 1. Hero Banner
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 240,
            onNavigate: widget.onNavigate,
            rightWidget: hero.highlights.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 12,
                      children: hero.highlights.map((h) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIconMapper.resolve(h.icon),
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      h.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      h.subtitle,
                                      style: const TextStyle(
                                        color: AppColors.brandOrangeLight,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      )
                    : null,
              ),

            // 2. Category Filter Bar + Search
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              ),
              child: CenteredContainer(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        final active = cat == _selectedCategory;
                        return MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.brandOrange
                                    : AppColors.softSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active
                                      ? AppColors.brandOrange
                                      : AppColors.cardBorder,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 220,
                          height: 38,
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Search gallery...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Toggle grid density',
                          onPressed: () =>
                              setState(() => _compactGrid = !_compactGrid),
                          icon: Icon(
                            _compactGrid
                                ? Icons.grid_on_rounded
                                : Icons.grid_view_rounded,
                            color: AppColors.brandOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3. Gallery Grid
            CenteredContainer(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: filtered.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Center(
                        child: Text(
                          'No gallery photos match your search.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.55,
                      ),
                      itemBuilder: (ctx, i) => _GalleryTile(
                        item: filtered[i],
                        onTap: () => _openLightbox(filtered, i),
                      ),
                    ),
            ),

            // 4. Bottom CTA Banner
            if (cta != null)
              Container(
                width: double.infinity,
                color: AppColors.darkBg,
                child: Stack(
                  children: [
                    if (cta.imageUrl != null)
                      Positioned.fill(child: NetworkPhoto(url: cta.imageUrl!)),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xF5111111),
                              const Color(0xD9161412),
                              const Color(0x9916120D),
                            ],
                          ),
                        ),
                      ),
                    ),
                    CenteredContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 34,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        runSpacing: 18,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (cta.eyebrow != null)
                                Text(
                                  cta.eyebrow!,
                                  style: const TextStyle(
                                    color: AppColors.brandOrangeLight,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                  children: [
                                    TextSpan(text: '${cta.title} '),
                                    if (cta.titleHighlight != null)
                                      TextSpan(
                                        text: cta.titleHighlight,
                                        style: const TextStyle(
                                          color: AppColors.brandOrange,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (cta.subtitle != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  cta.subtitle!,
                                  style: const TextStyle(
                                    color: AppColors.textLightMuted,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: [
                                  OrangeGradientButton(
                                    label: cta.ctaLabel ?? 'Download Catalogue',
                                    trailingIcon: Icons.download_rounded,
                                    borderRadius: 8,
                                    onPressed: () => widget.onNavigate(
                                      cta.ctaRoute ?? '/price-list',
                                    ),
                                  ),
                                  DarkOutlineButton(
                                    label: cta.secondaryCtaLabel ??
                                        'Watch Factory Tour',
                                    leadingIcon:
                                        Icons.play_circle_outline_rounded,
                                    borderRadius: 8,
                                    onPressed: () => widget.onNavigate(
                                      cta.secondaryCtaRoute ?? '/manufacturing',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 22,
                            runSpacing: 12,
                            children: ctaBadges.map((b) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIconMapper.resolve(b.iconName),
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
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

class _GalleryTile extends StatefulWidget {
  const _GalleryTile({required this.item, required this.onTap});

  final GalleryItem item;
  final VoidCallback onTap;

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: _hovered ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 220),
                child: NetworkPhoto(url: widget.item.imageUrl),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.86),
                    ],
                    stops: const [0.25, 0.55, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 48,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.brandOrangeLight,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      widget.item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFD5D0C8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hovered
                        ? AppColors.brandOrange
                        : Colors.black.withValues(alpha: 0.55),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.open_in_full_rounded,
                    size: 14,
                    color: Colors.white,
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


