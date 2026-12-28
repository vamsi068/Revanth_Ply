import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../data/supabase_api.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_components.dart';

class PriceListPage extends StatefulWidget {
  const PriceListPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  State<PriceListPage> createState() => _PriceListPageState();
}

class _PriceListPageState extends State<PriceListPage> {
  String _selectedCategory = 'All Products';
  String _selectedGrade = 'All Grades';
  final _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _pageSize = 8;

  // Callback form controllers
  final _cbFormKey = GlobalKey<FormState>();
  final _cbNameCtrl = TextEditingController();
  final _cbPhoneCtrl = TextEditingController();
  final _cbCityCtrl = TextEditingController();
  final _cbSizeQtyCtrl = TextEditingController();
  String? _cbSelectedProduct;
  bool _cbSubmitting = false;
  String? _cbSuccessMsg;
  String? _cbErrorMsg;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cbNameCtrl.dispose();
    _cbPhoneCtrl.dispose();
    _cbCityCtrl.dispose();
    _cbSizeQtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitCallback() async {
    if (!_cbFormKey.currentState!.validate()) return;
    setState(() {
      _cbSubmitting = true;
      _cbErrorMsg = null;
      _cbSuccessMsg = null;
    });
    try {
      await SupabaseApi.instance.submitEnquiry(
        EnquirySubmission(
          enquiryType: 'price_callback',
          fullName: _cbNameCtrl.text,
          phone: _cbPhoneCtrl.text,
          cityState: _cbCityCtrl.text,
          interestedIn: _cbSelectedProduct,
          sizeQuantity: _cbSizeQtyCtrl.text,
          sourcePage: 'price_list',
        ),
      );
      if (mounted) {
        setState(() {
          _cbSubmitting = false;
          _cbSuccessMsg =
              'Callback requested! Our sales desk will call you shortly with today\'s best offer.';
          _cbNameCtrl.clear();
          _cbPhoneCtrl.clear();
          _cbCityCtrl.clear();
          _cbSizeQtyCtrl.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cbSubmitting = false;
          _cbErrorMsg = e.toString();
        });
      }
    }
  }

  String _formatInr(double value) {
    final intVal = value.round().toString();
    if (intVal.length <= 3) return '₹ $intVal';
    final last3 = intVal.substring(intVal.length - 3);
    final rest = intVal.substring(0, intVal.length - 3);
    final buf = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) buf.write(',');
      buf.write(rest[i]);
    }
    return '₹ $buf,$last3';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 1040;
    final hero = widget.bundle.heroFor('price_list');
    final items = widget.bundle.priceListItems;
    final sidebarBadges = widget.bundle.badgesFor('price_list_sidebar');
    final categories = [
      'All Products',
      ...items.map((e) => e.category).toSet(),
    ];
    final grades = [
      'All Grades',
      ...items.map((e) => e.grade).toSet(),
    ];
    final productDropdownOptions =
        items.map((e) => e.productName).toSet().toList();

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = items.where((item) {
      if (_selectedCategory != 'All Products' &&
          item.category != _selectedCategory) {
        return false;
      }
      if (_selectedGrade != 'All Grades' && item.grade != _selectedGrade) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${item.productName} ${item.category} ${item.subtitle} ${item.grade} ${item.thicknessLabel}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 99);
    final safePage = _currentPage.clamp(1, totalPages);
    final start = (safePage - 1) * _pageSize;
    final pageItems = filtered.skip(start).take(_pageSize).toList();
    final endNum = (start + pageItems.length).clamp(0, filtered.length);

    return Column(
      children: [
        // 1. Hero Banner with Plywood Inset & Highlights Card
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 220,
            onNavigate: widget.onNavigate,
            rightWidget: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hero.insetImageUrl != null &&
                      hero.insetImageUrl!.isNotEmpty) ...[
                    NetworkPhoto(
                      url: hero.insetImageUrl!,
                      width: 145,
                      height: 100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: hero.highlights.map((h) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIconMapper.resolve(h.icon),
                                    size: 16,
                                    color: AppColors.brandGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      h.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 2. Category Filter Bar + Search + Grade Select
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              ),
              child: CenteredContainer(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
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
                            onTap: () => setState(() {
                              _selectedCategory = cat;
                              _currentPage = 1;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.brandOrange
                                    : AppColors.softSurface,
                                borderRadius: BorderRadius.circular(8),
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
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: 200,
                          height: 38,
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() => _currentPage = 1),
                            decoration: const InputDecoration(
                              hintText: 'Search product, grade...',
                              prefixIcon: Icon(Icons.search_rounded, size: 17),
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                        ),
                        Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: grades.contains(_selectedGrade)
                                  ? _selectedGrade
                                  : 'All Grades',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                              ),
                              items: grades
                                  .map((g) => DropdownMenuItem(
                                        value: g,
                                        child: Text('Grade: $g'),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() {
                                    _selectedGrade = v;
                                    _currentPage = 1;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3. Price Table + Right Callback Sidebar
            CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 28,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Wrap(
                        spacing: 14,
                        children: [
                          const _DotTag(
                            color: AppColors.brandGreen,
                            text: 'Prices Inclusive of GST',
                          ),
                          _DotTag(
                            color: AppColors.brandOrange,
                            text: 'Ex-Factory ${widget.bundle.shell.settings.addressLine2}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isCompact)
                    Column(
                      children: [
                        _buildPriceTable(
                          pageItems,
                          filtered.length,
                          start,
                          endNum,
                          safePage,
                          totalPages,
                        ),
                        const SizedBox(height: 24),
                        _buildRightSidebar(
                          productDropdownOptions,
                          sidebarBadges,
                        ),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 72,
                          child: _buildPriceTable(
                            pageItems,
                            filtered.length,
                            start,
                            endNum,
                            safePage,
                            totalPages,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 28,
                          child: _buildRightSidebar(
                            productDropdownOptions,
                            sidebarBadges,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildPriceTable(
    List<PriceListItem> items,
    int totalCount,
    int startIdx,
    int endNum,
    int safePage,
    int totalPages,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 820),
              child: Column(
                children: [
                  // Dark Table Header
                  Container(
                    color: const Color(0xFF23211E),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    child: const Row(
                      children: [
                        SizedBox(
                            width: 240, child: _TableHeadCell('PRODUCT')),
                        SizedBox(
                            width: 82,
                            child: _TableHeadCell('GRADE', center: true)),
                        SizedBox(
                            width: 90,
                            child: _TableHeadCell('THICKNESS', center: true)),
                        SizedBox(
                            width: 85,
                            child: _TableHeadCell('SIZE (Feet)', center: true)),
                        SizedBox(
                            width: 120,
                            child: _TableHeadCell('PRICE / SHEET (₹)',
                                center: true)),
                        SizedBox(
                            width: 115,
                            child: _TableHeadCell('STOCK', center: true)),
                        SizedBox(
                            width: 108,
                            child: _TableHeadCell('ENQUIRE', center: true)),
                      ],
                    ),
                  ),

                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(36),
                      child: Text(
                        'No price list entries match your current filter.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  else
                    for (int i = 0; i < items.length; i++)
                      _buildPriceRow(items[i], i.isOdd),
                ],
              ),
            ),
          ),

          // Table Footer & Pagination
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.softSurface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: AppColors.textMuted),
                    SizedBox(width: 6),
                    Text(
                      'Prices are indicative & may vary by quantity & location. Bulk/dealer rates on request.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalCount == 0
                          ? 'Showing 0 products'
                          : 'Showing ${startIdx + 1} – $endNum of $totalCount products',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textBody,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: safePage > 1
                          ? () => setState(() => _currentPage = safePage - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 30, minHeight: 30),
                      padding: EdgeInsets.zero,
                    ),
                    for (int p = 1; p <= totalPages; p++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () => setState(() => _currentPage = p),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p == safePage
                                  ? AppColors.brandOrange
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$p',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p == safePage
                                    ? Colors.white
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: safePage < totalPages
                          ? () => setState(() => _currentPage = safePage + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 30, minHeight: 30),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(PriceListItem item, bool shaded) {
    final gradeColor = AppIconMapper.resolveColor(item.gradeColor);
    final isInStock = item.stockStatus == 'In Stock';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: shaded ? AppColors.softSurface : Colors.white,
        border: const Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 240,
            child: Row(
              children: [
                NetworkPhoto(
                  url: item.imageUrl,
                  width: 52,
                  height: 44,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 82,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: gradeColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  item.grade,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              item.thicknessLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.textDark,
              ),
            ),
          ),
          SizedBox(
            width: 85,
            child: Text(
              item.sizeFeet,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textBody),
            ),
          ),
          SizedBox(
            width: 120,
            child: Column(
              children: [
                Text(
                  _formatInr(item.pricePerSheet),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  '₹ ${item.pricePerSqft.toStringAsFixed(0)} / sq.ft',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 115,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        isInStock ? AppColors.stockGreen : AppColors.stockAmber,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.stockStatus,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isInStock
                        ? AppColors.textDark
                        : const Color(0xFF9C6B00),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 108,
            child: Center(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _cbSelectedProduct = item.productName;
                    _cbSizeQtyCtrl.text =
                        '${item.thicknessLabel} (${item.grade}) — ${item.sizeFeet} ft';
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandOrangeDark,
                  side: const BorderSide(color: AppColors.brandOrange),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Enquire →',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightSidebar(
    List<String> productOptions,
    List<TrustBadge> sidebarBadges,
  ) {
    final settings = widget.bundle.shell.settings;
    return Column(
      children: [
        // Dark "Get Best Price" Callback Form Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Form(
            key: _cbFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    children: [
                      TextSpan(text: 'Get Best '),
                      TextSpan(
                        text: 'Price',
                        style: TextStyle(color: AppColors.brandGreen),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Share your requirement and our team will call you with today\'s best offer.',
                  style: TextStyle(
                    color: AppColors.textLightMuted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cbNameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Your Name',
                    prefixIcon: Icon(Icons.person_outline, size: 17),
                    isDense: true,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Name required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _cbPhoneCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined, size: 17),
                    isDense: true,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 7) ? 'Phone required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _cbCityCtrl,
                  decoration: const InputDecoration(
                    hintText: 'City',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 17),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: productOptions.contains(_cbSelectedProduct)
                      ? _cbSelectedProduct
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Select Product',
                    isDense: true,
                  ),
                  items: productOptions
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => _cbSelectedProduct = v),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _cbSizeQtyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Enter Size / Quantity (Optional)',
                    isDense: true,
                  ),
                ),
                if (_cbSuccessMsg != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.brandGreen.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _cbSuccessMsg!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                if (_cbErrorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _cbErrorMsg!,
                    style:
                        const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 14),
                OrangeGradientButton(
                  label: 'Request Callback',
                  trailingIcon: Icons.arrow_forward_rounded,
                  fullWidth: true,
                  borderRadius: 8,
                  isLoading: _cbSubmitting,
                  onPressed: _submitCallback,
                ),
                const Divider(height: 26, color: AppColors.darkBorder),
                Row(
                  children: [
                    const Icon(Icons.phone,
                        size: 14, color: AppColors.brandGreen),
                    const SizedBox(width: 8),
                    Text(
                      settings.phonePrimary,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.email_outlined,
                        size: 14, color: AppColors.brandGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        settings.emailPrimary,
                        style: const TextStyle(
                          color: AppColors.textLightMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  settings.workingHours,
                  style: const TextStyle(
                    color: AppColors.textLightMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Checklist Card
        if (sidebarBadges.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: sidebarBadges.map((b) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        AppIconMapper.resolve(b.iconName),
                        size: 17,
                        color: AppColors.brandGreen,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          b.title,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 16),

        // Download Catalogue Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              NetworkPhoto(
                url: settings.catalogueImageUrl ??
                    (widget.bundle.shell.footerProducts.isNotEmpty
                        ? widget.bundle.shell.footerProducts.first.imageUrl
                        : ''),
                width: 86,
                height: 76,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.catalogueTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OrangeGradientButton(
                      label: 'Download PDF',
                      trailingIcon: Icons.download_rounded,
                      borderRadius: 6,
                      fontSize: 11.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      onPressed: () => UrlHelper.open(settings.catalogueUrl),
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

class _TableHeadCell extends StatelessWidget {
  const _TableHeadCell(this.text, {this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.left,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _DotTag extends StatelessWidget {
  const _DotTag({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
      ],
    );
  }
}


