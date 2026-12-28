import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';
import '../security/security_guard.dart';
import 'models.dart';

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

  Map<String, String> get _writeHeaders => {
        'apikey': SupabaseConfig.publishableKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Prefer': 'return=minimal',
      };

  SiteBundle? get cachedBundle => _cachedBundle;

  void clearCache() => _cachedBundle = null;

  Uri _buildUri(String table, Map<String, String> queryParams) {
    final base = SupabaseConfig.restBaseUrl.endsWith('/')
        ? SupabaseConfig.restBaseUrl.substring(
            0, SupabaseConfig.restBaseUrl.length - 1)
        : SupabaseConfig.restBaseUrl;
    final uri = Uri.parse('$base/$table').replace(queryParameters: queryParams);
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

  /// Preloads ALL site content in a single parallel wave so every page switch
  /// is 100% instantaneous with zero loading spinners.
  Future<SiteBundle> fetchSiteBundle({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedBundle != null) {
      return _cachedBundle!;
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

    final settingsRows = results[0];
    if (settingsRows.isEmpty) {
      throw const SupabaseApiException(
        'Site configuration is being updated. Please refresh shortly.',
      );
    }

    final settings = SiteSettings.fromJson(settingsRows.first);
    final navItems = results[1].map(NavItem.fromJson).toList();

    final heroes = <String, PageHero>{};
    for (final row in results[2]) {
      final h = PageHero.fromJson(row);
      heroes[h.pageKey] = h;
    }

    final badgesBySection = <String, List<TrustBadge>>{};
    for (final row in results[3]) {
      final b = TrustBadge.fromJson(row);
      badgesBySection.putIfAbsent(b.sectionKey, () => []).add(b);
    }

    final products = results[4].map(ProductItem.fromJson).toList();
    final priceListItems = results[5].map(PriceListItem.fromJson).toList();

    final statsBySection = <String, List<CompanyStat>>{};
    for (final row in results[6]) {
      final s = CompanyStat.fromJson(row);
      statsBySection.putIfAbsent(s.sectionKey, () => []).add(s);
    }

    final aboutSections = <String, AboutSection>{};
    for (final row in results[7]) {
      final a = AboutSection.fromJson(row);
      aboutSections[a.sectionKey] = a;
    }

    final teamMembers = results[8].map(TeamMember.fromJson).toList();
    final manufacturingStages =
        results[9].map(ManufacturingStage.fromJson).toList();
    final manufacturingHighlights =
        results[10].map(ManufacturingHighlight.fromJson).toList();
    final galleryItems = results[11].map(GalleryItem.fromJson).toList();
    final jobOpenings = results[12].map(JobOpening.fromJson).toList();

    final shell = SiteShellData(
      settings: settings,
      navItems: navItems,
      footerTrustBadges: badgesBySection['global_footer'] ?? const [],
      footerProducts: products.where((p) => p.showInFooter).toList(),
    );

    final bundle = SiteBundle(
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

    _cachedBundle = bundle;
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
