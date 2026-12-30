import 'package:material_ui/material_ui.dart';
import 'data/models.dart';
import 'data/supabase_api.dart';
import 'pages/about_page.dart';
import 'pages/careers_page.dart';
import 'pages/contact_page.dart';
import 'pages/gallery_page.dart';
import 'pages/home_page.dart';
import 'pages/manufacturing_page.dart';
import 'pages/price_list_page.dart';
import 'pages/products_page.dart';
import 'theme/app_theme.dart';
import 'widgets/shared_components.dart';
import 'widgets/site_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RevanthPlyApp());
}

class RevanthPlyApp extends StatelessWidget {
  const RevanthPlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Revanth Ply — Strong Sheets. Beautiful Spaces.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const _AppRouterHost(),
    );
  }
}

class _AppRouterHost extends StatefulWidget {
  const _AppRouterHost();

  @override
  State<_AppRouterHost> createState() => _AppRouterHostState();
}

class _AppRouterHostState extends State<_AppRouterHost> {
  final ScrollController _scrollController = ScrollController();

  SiteBundle? _bundle;
  Object? _error;
  bool _loading = true;
  String _currentRoute = '/';
  String? _selectedProductCategory;

  @override
  void initState() {
    super.initState();
    final cached = SupabaseApi.instance.loadCachedSiteBundle();
    if (cached != null) {
      // Instant render on frame 1 from cache / early HTML prefetch,
      // then silently revalidate fresh data from Supabase in background.
      _bundle = cached;
      _loading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _warmAssetCache(cached);
      });
      _refreshSilently();
    } else {
      _loadAllData();
    }
  }

  Future<void> _refreshSilently() async {
    try {
      final fresh =
          await SupabaseApi.instance.fetchSiteBundle(forceRefresh: true);
      if (!mounted) return;
      setState(() => _bundle = fresh);
    } catch (_) {
      // Keep already-rendered cached bundle smoothly if offline.
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bundle = await SupabaseApi.instance
          .fetchSiteBundle(forceRefresh: forceRefresh);
      if (!mounted) return;
      // Warm asset image cache in background for instant rendering
      _warmAssetCache(bundle);
      setState(() {
        _bundle = bundle;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _warmAssetCache(SiteBundle bundle) {
    final assetPaths = <String>{
      'assets/images/revanth_logo.png',
      for (final h in bundle.heroes.values)
        if (h.backgroundImageUrl.startsWith('assets/')) h.backgroundImageUrl,
      for (final p in bundle.products.take(8))
        if (p.imageUrl.startsWith('assets/')) p.imageUrl,
    };
    for (final path in assetPaths) {
      precacheImage(AssetImage(path), context);
    }
  }

  void _navigateTo(String route) {
    if (_currentRoute == route && _selectedProductCategory == null) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    setState(() {
      _currentRoute = route;
      if (route != '/products') {
        _selectedProductCategory = null;
      }
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _openProductCategory(String category) {
    setState(() {
      _selectedProductCategory = category;
      _currentRoute = '/products';
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Widget _buildCurrentPage(SiteBundle bundle) {
    switch (_currentRoute) {
      case '/about':
        return AboutPage(
          key: const ValueKey('/about'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/careers':
        return CareersPage(
          key: const ValueKey('/careers'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/products':
        return ProductsPage(
          key: ValueKey('/products_${_selectedProductCategory ?? 'all'}'),
          bundle: bundle,
          onNavigate: _navigateTo,
          initialCategory: _selectedProductCategory,
        );
      case '/manufacturing':
        return ManufacturingPage(
          key: const ValueKey('/manufacturing'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/gallery':
        return GalleryPage(
          key: const ValueKey('/gallery'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/price-list':
        return PriceListPage(
          key: const ValueKey('/price-list'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/contact':
        return ContactPage(
          key: const ValueKey('/contact'),
          bundle: bundle,
          onNavigate: _navigateTo,
        );
      case '/':
      default:
        return HomePage(
          key: const ValueKey('/'),
          bundle: bundle,
          onNavigate: _navigateTo,
          onSelectProductCategory: _openProductCategory,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const BrandedSplashScreen();
    }

    if (_error != null || _bundle == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBg,
        body: SupabaseErrorView(
          error: _error ?? 'Unable to load content.',
          dark: true,
          onRetry: () {
            SupabaseApi.instance.clearCache();
            _loadAllData(forceRefresh: true);
          },
        ),
      );
    }

    final bundle = _bundle!;
    return SiteShell(
      shell: bundle.shell,
      currentRoute: _currentRoute,
      onNavigate: _navigateTo,
      onSelectProductCategory: _openProductCategory,
      scrollController: _scrollController,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: _buildCurrentPage(bundle),
      ),
    );
  }
}
