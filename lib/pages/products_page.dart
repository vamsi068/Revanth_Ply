import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/enquiry_dialog.dart';
import '../widgets/shared_components.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
    this.initialCategory,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;
  final String? initialCategory;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedGrades = {};
  final Set<String> _selectedThicknesses = {};
  final Set<String> _selectedFinishes = {};

  final _searchCtrl = TextEditingController();
  String _sortBy = 'featured';
  bool _gridView = true;
  int _currentPage = 1;
  static const int _pageSize = 8;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selectedCategories.add(widget.initialCategory!);
    }
  }

  @override
  void didUpdateWidget(covariant ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory &&
        widget.initialCategory != null &&
        widget.initialCategory!.isNotEmpty) {
      setState(() {
        _selectedCategories
          ..clear()
          ..add(widget.initialCategory!);
        _currentPage = 1;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ProductItem> _applyFilters(List<ProductItem> all) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = all.where((p) {
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(p.category)) {
        return false;
      }
      if (_selectedGrades.isNotEmpty && !_selectedGrades.contains(p.grade)) {
        return false;
      }
      if (_selectedThicknesses.isNotEmpty &&
          !p.thicknessOptions.any(_selectedThicknesses.contains)) {
        return false;
      }
      if (_selectedFinishes.isNotEmpty &&
          !p.finishOptions.any(_selectedFinishes.contains)) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${p.name} ${p.category} ${p.grade} ${p.shortTagline} ${p.highlightText} ${p.description}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'price_asc':
        filtered.sort((a, b) => a.pricePerSqft.compareTo(b.pricePerSqft));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.pricePerSqft.compareTo(a.pricePerSqft));
        break;
      case 'name_asc':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        filtered.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    return filtered;
  }

  bool get _hasActiveFilters =>
      _selectedCategories.isNotEmpty ||
      _selectedGrades.isNotEmpty ||
      _selectedThicknesses.isNotEmpty ||
      _selectedFinishes.isNotEmpty ||
      _searchCtrl.text.trim().isNotEmpty;

  void _clearFilters() {
    setState(() {
      _selectedCategories.clear();
      _selectedGrades.clear();
      _selectedThicknesses.clear();
      _selectedFinishes.clear();
      _searchCtrl.clear();
      _currentPage = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 980;
    final hero = widget.bundle.heroFor('products');
    final allProducts = widget.bundle.products;
    final ctaBadges = widget.bundle.badgesFor('products_cta');
    final categories = allProducts.map((p) => p.category).toSet().toList();
    final grades = allProducts.map((p) => p.grade).toSet().toList();
    final thicknesses = <String>{
      for (final p in allProducts) ...p.thicknessOptions,
    }.toList();
    final finishes = <String>{
      for (final p in allProducts) ...p.finishOptions,
    }.toList();

    final filtered = _applyFilters(allProducts);
    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 99);
    final safePage = _currentPage.clamp(1, totalPages);
    final start = (safePage - 1) * _pageSize;
    final pageItems = filtered.skip(start).take(_pageSize).toList();
    final ctaSection = widget.bundle.aboutSections['products_cta'];

    return Column(
      children: [
        // 1. Hero Banner with 4 Feature Badges
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 220,
            onNavigate: widget.onNavigate,
            rightWidget: hero.highlights.isNotEmpty
                ? Wrap(
                    spacing: 18,
                    runSpacing: 10,
                    alignment: WrapAlignment.end,
                    children: hero.highlights.map((h) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.42),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIconMapper.resolve(h.icon),
                                  color: AppColors.brandGreen,
                                  size: 16,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  h.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      )
                    : null,
              ),

            // 2. Main Filter Sidebar + Product Catalog
            CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 34,
              ),
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSidebar(categories, grades, thicknesses, finishes),
                        const SizedBox(height: 24),
                        _buildCatalogArea(
                          width,
                          filtered.length,
                          pageItems,
                          safePage,
                          totalPages,
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 248,
                          child: _buildSidebar(
                            categories,
                            grades,
                            thicknesses,
                            finishes,
                          ),
                        ),
                        const SizedBox(width: 26),
                        Expanded(
                          child: _buildCatalogArea(
                            width,
                            filtered.length,
                            pageItems,
                            safePage,
                            totalPages,
                          ),
                        ),
                      ],
                    ),
            ),

            // 3. Bottom Dark CTA Strip
            if (ctaSection != null)
              Container(
                width: double.infinity,
                color: AppColors.darkBg,
                child: Stack(
                  children: [
                    if (ctaSection.imageUrl != null)
                      Positioned.fill(
                        child: NetworkPhoto(url: ctaSection.imageUrl!),
                      ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xF5111111),
                              const Color(0xE8161412),
                              const Color(0xB8181410),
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
                        runSpacing: 22,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 500),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (ctaSection.eyebrow != null)
                                  Text(
                                    ctaSection.eyebrow!,
                                    style: const TextStyle(
                                      color: AppColors.brandOrangeLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontFamily: 'Plus Jakarta Sans',
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    children: [
                                      TextSpan(text: '${ctaSection.title} '),
                                      if (ctaSection.titleHighlight != null)
                                        TextSpan(
                                          text: ctaSection.titleHighlight,
                                          style: const TextStyle(
                                            color: AppColors.brandGreen,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (ctaSection.subtitle != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    ctaSection.subtitle!,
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
                                      label: ctaSection.ctaLabel ??
                                          'Talk To Our Expert',
                                      trailingIcon: Icons.arrow_forward_rounded,
                                      borderRadius: 8,
                                      onPressed: () => widget.onNavigate(
                                        ctaSection.ctaRoute ?? '/contact',
                                      ),
                                    ),
                                    DarkOutlineButton(
                                      label: ctaSection.secondaryCtaLabel ??
                                          'Download Catalogue',
                                      leadingIcon: Icons.download_rounded,
                                      borderRadius: 8,
                                      onPressed: () => widget.onNavigate(
                                        ctaSection.secondaryCtaRoute ??
                                            '/price-list',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 20,
                            runSpacing: 16,
                            children: ctaBadges.map((b) {
                              return SizedBox(
                                width: 130,
                                child: Column(
                                  children: [
                                    Icon(
                                      AppIconMapper.resolve(b.iconName),
                                      color: AppColors.brandOrangeLight,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      b.title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (b.subtitle != null)
                                      Text(
                                        b.subtitle!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: AppColors.textLightMuted,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                  ],
                                ),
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

  Widget _buildSidebar(
    List<String> categories,
    List<String> grades,
    List<String> thicknesses,
    List<String> finishes,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.filter_list_rounded,
                          size: 18, color: AppColors.textDark),
                      SizedBox(width: 8),
                      Text(
                        'Filter Products',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  if (_hasActiveFilters)
                    TextButton(
                      onPressed: _clearFilters,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: Size.zero,
                      ),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: AppColors.brandOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 22, color: AppColors.divider),
              _FilterCheckboxGroup(
                title: 'Product Category',
                options: categories,
                selected: _selectedCategories,
                onToggle: (v) => setState(() {
                  if (!_selectedCategories.remove(v)) {
                    _selectedCategories.add(v);
                  }
                  _currentPage = 1;
                }),
              ),
              const Divider(height: 22, color: AppColors.divider),
              _FilterCheckboxGroup(
                title: 'Grade',
                options: grades,
                selected: _selectedGrades,
                onToggle: (v) => setState(() {
                  if (!_selectedGrades.remove(v)) {
                    _selectedGrades.add(v);
                  }
                  _currentPage = 1;
                }),
              ),
              const Divider(height: 22, color: AppColors.divider),
              const Text(
                'Thickness',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: thicknesses.map((t) {
                  final active = _selectedThicknesses.contains(t);
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        if (!_selectedThicknesses.remove(t)) {
                          _selectedThicknesses.add(t);
                        }
                        _currentPage = 1;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: active ? AppColors.brandOrange : AppColors.softSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: active
                                ? AppColors.brandOrange
                                : AppColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          t,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.textBody,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Divider(height: 22, color: AppColors.divider),
              _FilterCheckboxGroup(
                title: 'Finish',
                options: finishes,
                selected: _selectedFinishes,
                onToggle: (v) => setState(() {
                  if (!_selectedFinishes.remove(v)) {
                    _selectedFinishes.add(v);
                  }
                  _currentPage = 1;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Expert Help Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.darkBg,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if ((widget.bundle.shell.settings.locationImageUrl ?? '').isNotEmpty)
                Positioned.fill(
                  child: NetworkPhoto(
                    url: widget.bundle.shell.settings.locationImageUrl!,
                  ),
                ),
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xE8241910), Color(0xF015110D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BrandLogo(
                      brandName: widget.bundle.shell.settings.brandName,
                      brandHighlight: widget.bundle.shell.settings.brandHighlight,
                      brandSubtitle: widget.bundle.shell.settings.brandSubtitle,
                      logoUrl: widget.bundle.shell.settings.logoUrl,
                      compact: true,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Need Help Choosing?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Talk to our plywood expert today.',
                      style: TextStyle(
                        color: AppColors.textLightMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OrangeGradientButton(
                      label: 'Get Expert Advice',
                      trailingIcon: Icons.arrow_forward_rounded,
                      fullWidth: true,
                      borderRadius: 8,
                      fontSize: 12.5,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      onPressed: () => showQuickEnquiryDialog(
                        context,
                        shell: widget.bundle.shell,
                        sourcePage: 'products_sidebar',
                      ),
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

  Widget _buildCatalogArea(
    double width,
    int totalMatched,
    List<ProductItem> pageItems,
    int safePage,
    int totalPages,
  ) {
    final cols = width >= 1220 ? 4 : (width >= 900 ? 3 : (width >= 600 ? 2 : 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Toolbar
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'All Products  ',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      TextSpan(
                        text: '($totalMatched Products)',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'From interiors to exteriors, choose the perfect sheet for your project.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 210,
                  height: 40,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() => _currentPage = 1),
                    decoration: const InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sortBy,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'featured', child: Text('Sort by: Featured')),
                        DropdownMenuItem(
                            value: 'price_asc', child: Text('Price: Low to High')),
                        DropdownMenuItem(
                            value: 'price_desc', child: Text('Price: High to Low')),
                        DropdownMenuItem(
                            value: 'name_asc', child: Text('Name: A to Z')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _sortBy = v);
                      },
                    ),
                  ),
                ),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _gridView = true),
                        icon: Icon(
                          Icons.grid_view_rounded,
                          size: 18,
                          color: _gridView ? Colors.white : AppColors.textMuted,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: _gridView
                              ? AppColors.brandOrange
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _gridView = false),
                        icon: Icon(
                          Icons.view_list_rounded,
                          size: 18,
                          color: !_gridView ? Colors.white : AppColors.textMuted,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: !_gridView
                              ? AppColors.brandOrange
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (pageItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(42),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded,
                    size: 40, color: AppColors.textMuted),
                const SizedBox(height: 12),
                const Text(
                  'No products match your selected filters.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 14),
                OrangeGradientButton(
                  label: 'Reset Filters',
                  onPressed: _clearFilters,
                ),
              ],
            ),
          )
        else if (_gridView)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pageItems.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.84,
            ),
            itemBuilder: (ctx, i) => _ProductGridCard(
              product: pageItems[i],
              onOpenDetail: () => _showProductDetail(pageItems[i]),
            ),
          )
        else
          Column(
            children: pageItems
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _ProductListCard(
                      product: p,
                      onOpenDetail: () => _showProductDetail(p),
                    ),
                  ),
                )
                .toList(),
          ),

        // Pagination
        if (totalPages > 1) ...[
          const SizedBox(height: 26),
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _PageButton(
                  icon: Icons.chevron_left_rounded,
                  disabled: safePage <= 1,
                  onTap: () => setState(() => _currentPage = safePage - 1),
                ),
                for (int p = 1; p <= totalPages; p++)
                  _PageButton(
                    label: '$p',
                    active: p == safePage,
                    onTap: () => setState(() => _currentPage = p),
                  ),
                _PageButton(
                  label: 'Next →',
                  disabled: safePage >= totalPages,
                  onTap: () => setState(() => _currentPage = safePage + 1),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showProductDetail(ProductItem product) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    NetworkPhoto(
                      url: product.imageUrl,
                      height: 220,
                      width: double.infinity,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.6),
                        child: IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(
                            label: Text(product.category),
                            backgroundColor: AppColors.brandGreenSoft,
                            labelStyle: const TextStyle(
                              color: AppColors.brandGreenDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            side: BorderSide.none,
                          ),
                          Chip(
                            label: Text(product.grade),
                            backgroundColor: AppColors.brandOrangeSoft,
                            labelStyle: const TextStyle(
                              color: AppColors.brandOrangeDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: AppColors.textBody,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Available Thicknesses: ${product.thicknessOptions.join(', ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Finishes: ${product.finishOptions.join(', ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textBody,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '₹ ${product.pricePerSqft.toStringAsFixed(0)} ',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandOrangeDark,
                                  ),
                                ),
                                TextSpan(
                                  text: product.priceUnit,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OrangeGradientButton(
                            label: 'Enquire Now',
                            trailingIcon: Icons.arrow_forward_rounded,
                            borderRadius: 8,
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              showQuickEnquiryDialog(
                                context,
                                shell: widget.bundle.shell,
                                preselectedProduct: product.name,
                                sourcePage: 'products_detail',
                              );
                            },
                          ),
                        ],
                      ),
                    ],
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

class _FilterCheckboxGroup extends StatelessWidget {
  const _FilterCheckboxGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        for (final opt in options)
          InkWell(
            onTap: () => onToggle(opt),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: selected.contains(opt),
                      onChanged: (_) => onToggle(opt),
                      activeColor: AppColors.brandOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      opt,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: selected.contains(opt)
                            ? AppColors.textDark
                            : AppColors.textBody,
                        fontWeight: selected.contains(opt)
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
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

class _ProductGridCard extends StatefulWidget {
  const _ProductGridCard({
    required this.product,
    required this.onOpenDetail,
  });

  final ProductItem product;
  final VoidCallback onOpenDetail;

  @override
  State<_ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<_ProductGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onOpenDetail,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? AppColors.brandOrange : AppColors.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? const Color(0x1E000000)
                    : const Color(0x0A000000),
                blurRadius: _hovered ? 18 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 50,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkPhoto(
                      url: p.imageUrl,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(11),
                      ),
                    ),
                    if (p.badgeLabel != null)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppIconMapper.resolveColor(p.badgeColor),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            p.badgeLabel!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.shortTagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            AppIconMapper.resolve(p.highlightIcon),
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              p.highlightText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textBody,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Divider(height: 12, color: AppColors.divider),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: RichText(
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '₹ ${p.pricePerSqft.toStringAsFixed(0)} ',
                                    style: const TextStyle(
                                      color: AppColors.brandOrangeDark,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextSpan(
                                    text: p.priceUnit,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _hovered
                                  ? AppColors.brandOrange
                                  : Colors.transparent,
                              border: Border.all(
                                color: AppColors.brandOrange.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: _hovered ? Colors.white : AppColors.brandOrange,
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
        ),
      ),
    );
  }
}

class _ProductListCard extends StatelessWidget {
  const _ProductListCard({
    required this.product,
    required this.onOpenDetail,
  });

  final ProductItem product;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          NetworkPhoto(
            url: product.imageUrl,
            width: 140,
            height: 100,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.shortTagline}  •  ${product.highlightText}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Text(
                  product.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textBody),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹ ${product.pricePerSqft.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: AppColors.brandOrangeDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                product.priceUnit,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 10),
              OrangeGradientButton(
                label: 'Details',
                borderRadius: 6,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                fontSize: 12,
                onPressed: onOpenDetail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    this.label,
    this.icon,
    this.active = false,
    this.disabled = false,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final bool active;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: label != null && label!.length > 2 ? 14 : 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: active ? AppColors.brandOrange : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.brandOrange : AppColors.cardBorder,
            ),
          ),
          child: icon != null
              ? Icon(
                  icon,
                  size: 16,
                  color: disabled ? AppColors.cardBorder : AppColors.textDark,
                )
              : Text(
                  label ?? '',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? Colors.white
                        : (disabled ? AppColors.textMuted : AppColors.textDark),
                  ),
                ),
        ),
      ),
    );
  }
}


