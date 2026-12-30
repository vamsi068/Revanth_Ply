import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';
import '../security/security_guard.dart';
import 'models.dart';
import 'web_cache.dart';

class SupabaseApiException implements Exception {
  const SupabaseApiException(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => message;
}

class SupabaseApi {
  SupabaseApi._();

  static final SupabaseApi instance = SupabaseApi._();

  static const Duration _timeout = Duration(seconds: 12);
  final http.Client _client = http.Client();
  SiteBundle? _cachedBundle;

  Map<String, String> get _readHeaders => {
        'apikey': SupabaseConfig.publishableKey,
        'Accept': 'application/json',
      };

  Map<String, String> get _rpcHeaders => {
        'apikey': SupabaseConfig.publishableKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> get _writeHeaders => {
        'apikey': SupabaseConfig.publishableKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Prefer': 'return=minimal',
      };

  SiteBundle? get cachedBundle => _cachedBundle;

  void clearCache() {
    _cachedBundle = null;
    WebCache.clear();
  }

  /// Synchronously loads the cached Supabase bundle from browser localStorage
  /// (populated by previous visits or the parallel HTML early-prefetch script).
  SiteBundle? loadCachedSiteBundle() {
    if (_cachedBundle != null) return _cachedBundle;
    final raw = WebCache.readBundleJson();
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final bundle = _parseBundleMap(decoded);
        _cachedBundle = bundle;
        return bundle;
      }
    } catch (_) {
      WebCache.clear();
    }
    return null;
  }

  Uri _buildUri(String path, Map<String, String> queryParams) {
    final base = SupabaseConfig.restBaseUrl.endsWith('/')
        ? SupabaseConfig.restBaseUrl.substring(
            0, SupabaseConfig.restBaseUrl.length - 1)
        : SupabaseConfig.restBaseUrl;
    final uri = Uri.parse('$base/$path').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    SecurityGuard.assertSafeApiUri(uri, SupabaseConfig.restBaseUrl);
    return uri;
  }

  Future<List<Map<String, dynamic>>> _getList(
    String table,
    Map<String, String> queryParams,
  ) async {
    final uri = _buildUri(table, queryParams);
    final response =
        await _client.get(uri, headers: _readHeaders).timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _parseFriendlyError(response);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  SupabaseApiException _parseFriendlyError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final code = decoded['code']?.toString();
        final rawMsg = (decoded['message'] ?? '').toString();
        if (code == 'P0001' && rawMsg.isNotEmpty) {
          return SupabaseApiException(rawMsg,
              code: code, statusCode: response.statusCode);
        }
        if (code == '23514') {
          return SupabaseApiException(
            'Please verify your details and try again.',
            code: code,
            statusCode: response.statusCode,
          );
        }
      }
    } catch (_) {}
    return SupabaseApiException(
      'Unable to connect right now. Please check your internet connection and try again.',
      statusCode: response.statusCode,
    );
  }

  List<Map<String, dynamic>> _extractRows(dynamic value) {
    if (value is List) {
      return value.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  SiteBundle _parseBundleMap(Map<String, dynamic> map) {
    final settingsRows = _extractRows(map['site_settings']);
    if (settingsRows.isEmpty) {
      throw const SupabaseApiException(
        'Site configuration is being updated. Please refresh shortly.',
      );
    }

    final settings = SiteSettings.fromJson(settingsRows.first);
    final navItems =
        _extractRows(map['navigation_items']).map(NavItem.fromJson).toList();

    final heroes = <String, PageHero>{};
    for (final row in _extractRows(map['page_heroes'])) {
      final h = PageHero.fromJson(row);
      heroes[h.pageKey] = h;
    }

    final badgesBySection = <String, List<TrustBadge>>{};
    for (final row in _extractRows(map['trust_badges'])) {
      final b = TrustBadge.fromJson(row);
      badgesBySection.putIfAbsent(b.sectionKey, () => []).add(b);
    }

    final products =
        _extractRows(map['products']).map(ProductItem.fromJson).toList();
    final priceListItems = _extractRows(map['price_list_items'])
        .map(PriceListItem.fromJson)
        .toList();

    final statsBySection = <String, List<CompanyStat>>{};
    for (final row in _extractRows(map['company_stats'])) {
      final s = CompanyStat.fromJson(row);
      statsBySection.putIfAbsent(s.sectionKey, () => []).add(s);
    }

    final aboutSections = <String, AboutSection>{};
    for (final row in _extractRows(map['about_sections'])) {
      final a = AboutSection.fromJson(row);
      aboutSections[a.sectionKey] = a;
    }

    final teamMembers =
        _extractRows(map['team_members']).map(TeamMember.fromJson).toList();
    final manufacturingStages = _extractRows(map['manufacturing_stages'])
        .map(ManufacturingStage.fromJson)
        .toList();
    final manufacturingHighlights =
        _extractRows(map['manufacturing_highlights'])
            .map(ManufacturingHighlight.fromJson)
            .toList();
    final galleryItems =
        _extractRows(map['gallery_items']).map(GalleryItem.fromJson).toList();
    final jobOpenings =
        _extractRows(map['job_openings']).map(JobOpening.fromJson).toList();

    final shell = SiteShellData(
      settings: settings,
      navItems: navItems,
      footerTrustBadges: badgesBySection['global_footer'] ?? const [],
      footerProducts: products.where((p) => p.showInFooter).toList(),
    );

    return SiteBundle(
      shell: shell,
      heroes: heroes,
      badgesBySection: badgesBySection,
      products: products,
      priceListItems: priceListItems,
      statsBySection: statsBySection,
      aboutSections: aboutSections,
      teamMembers: teamMembers,
      manufacturingStages: manufacturingStages,
      manufacturingHighlights: manufacturingHighlights,
      galleryItems: galleryItems,
      jobOpenings: jobOpenings,
    );
  }

  /// Fetches all site data in 1 single RPC round-trip (get_site_bundle),
  /// falling back seamlessly to parallel table queries if the RPC hasn't
  /// been applied yet, and persists the fresh JSON to browser localStorage.
  Future<SiteBundle> fetchSiteBundle({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedBundle != null) {
      return _cachedBundle!;
    }

    // Fast path: 1 single HTTP round-trip via Postgres RPC
    try {
      final rpcUri = _buildUri('rpc/get_site_bundle', const {});
      final rpcResp = await _client
          .post(rpcUri, headers: _rpcHeaders, body: '{}')
          .timeout(_timeout);
      if (rpcResp.statusCode >= 200 && rpcResp.statusCode < 300) {
        final decoded = jsonDecode(rpcResp.body);
        if (decoded is Map<String, dynamic>) {
          final bundle = _parseBundleMap(decoded);
          _cachedBundle = bundle;
          WebCache.writeBundleJson(rpcResp.body);
          return bundle;
        }
      }
    } catch (_) {
      // Fall through to parallel REST queries if RPC is not yet deployed.
    }

    final results = await Future.wait([
      _getList('site_settings', {'select': '*', 'limit': '1'}),
      _getList('navigation_items', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('page_heroes', {'select': '*'}),
      _getList('trust_badges', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('products', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('price_list_items', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('company_stats', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('about_sections', {'select': '*'}),
      _getList('team_members', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('manufacturing_stages', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'step_number.asc',
      }),
      _getList('manufacturing_highlights', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('gallery_items', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
      _getList('job_openings', {
        'select': '*',
        'is_active': 'eq.true',
        'order': 'sort_order.asc',
      }),
    ]);

    final combinedMap = <String, dynamic>{
      'site_settings': results[0],
      'navigation_items': results[1],
      'page_heroes': results[2],
      'trust_badges': results[3],
      'products': results[4],
      'price_list_items': results[5],
      'company_stats': results[6],
      'about_sections': results[7],
      'team_members': results[8],
      'manufacturing_stages': results[9],
      'manufacturing_highlights': results[10],
      'gallery_items': results[11],
      'job_openings': results[12],
    };

    final bundle = _parseBundleMap(combinedMap);
    _cachedBundle = bundle;
    try {
      WebCache.writeBundleJson(jsonEncode(combinedMap));
    } catch (_) {}
    return bundle;
  }

  Future<void> submitEnquiry(EnquirySubmission enquiry) async {
    SecurityGuard.checkSubmissionRateLimit();
    final uri = _buildUri('enquiries', const {});
    final response = await _client
        .post(uri, headers: _writeHeaders, body: jsonEncode(enquiry.toJson()))
        .timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _parseFriendlyError(response);
    }
  }

  Future<void> submitCareerApplication(
    CareerApplicationSubmission application,
  ) async {
    SecurityGuard.checkSubmissionRateLimit();
    final uri = _buildUri('career_applications', const {});
    final response = await _client
        .post(
          uri,
          headers: _writeHeaders,
          body: jsonEncode(application.toJson()),
        )
        .timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _parseFriendlyError(response);
    }
  }
}
