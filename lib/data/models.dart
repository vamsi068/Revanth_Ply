import '../security/security_guard.dart';

class LocationHighlight {
  const LocationHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String icon;
  final String title;
  final String subtitle;

  factory LocationHighlight.fromJson(Map<String, dynamic> json) {
    return LocationHighlight(
      icon: (json['icon'] ?? 'location_on').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
    );
  }
}

class SiteSettings {
  const SiteSettings({
    required this.id,
    required this.brandName,
    required this.brandHighlight,
    required this.brandSubtitle,
    this.logoUrl,
    required this.tagline,
    required this.motto,
    required this.certificationText,
    required this.copyrightText,
    required this.madeInText,
    required this.phonePrimary,
    this.phoneSecondary,
    required this.whatsappNumber,
    required this.whatsappCtaText,
    required this.emailPrimary,
    this.emailSales,
    this.emailResponseNote,
    required this.addressLine1,
    required this.addressLine2,
    required this.country,
    required this.workingHours,
    required this.mapLat,
    required this.mapLng,
    required this.mapDirectionsUrl,
    this.mapEmbedUrl,
    required this.locationTitle,
    required this.locationSummary,
    this.locationImageUrl,
    required this.locationHighlights,
    required this.catalogueTitle,
    this.catalogueImageUrl,
    required this.catalogueUrl,
    required this.factoryTourUrl,
    required this.headerCtaLabel,
    this.socialFacebook,
    this.socialInstagram,
    this.socialLinkedin,
    this.socialYoutube,
    this.privacyUrl,
    this.termsUrl,
  });

  final int id;
  final String brandName;
  final String brandHighlight;
  final String brandSubtitle;
  final String? logoUrl;
  final String tagline;
  final String motto;
  final String certificationText;
  final String copyrightText;
  final String madeInText;
  final String phonePrimary;
  final String? phoneSecondary;
  final String whatsappNumber;
  final String whatsappCtaText;
  final String emailPrimary;
  final String? emailSales;
  final String? emailResponseNote;
  final String addressLine1;
  final String addressLine2;
  final String country;
  final String workingHours;
  final double mapLat;
  final double mapLng;
  final String mapDirectionsUrl;
  final String? mapEmbedUrl;
  final String locationTitle;
  final String locationSummary;
  final String? locationImageUrl;
  final List<LocationHighlight> locationHighlights;
  final String catalogueTitle;
  final String? catalogueImageUrl;
  final String catalogueUrl;
  final String factoryTourUrl;
  final String headerCtaLabel;
  final String? socialFacebook;
  final String? socialInstagram;
  final String? socialLinkedin;
  final String? socialYoutube;
  final String? privacyUrl;
  final String? termsUrl;

  factory SiteSettings.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['location_highlights'];
    final highlights = rawHighlights is List
        ? rawHighlights
            .whereType<Map<String, dynamic>>()
            .map(LocationHighlight.fromJson)
            .toList()
        : <LocationHighlight>[];

    return SiteSettings(
      id: _toInt(json['id']),
      brandName: (json['brand_name'] ?? '').toString(),
      brandHighlight: (json['brand_highlight'] ?? '').toString(),
      brandSubtitle: (json['brand_subtitle'] ?? '').toString(),
      logoUrl: json['logo_url']?.toString(),
      tagline: (json['tagline'] ?? '').toString(),
      motto: (json['motto'] ?? '').toString(),
      certificationText: (json['certification_text'] ?? '').toString(),
      copyrightText: (json['copyright_text'] ?? '').toString(),
      madeInText: (json['made_in_text'] ?? '').toString(),
      phonePrimary: (json['phone_primary'] ?? '').toString(),
      phoneSecondary: json['phone_secondary']?.toString(),
      whatsappNumber: (json['whatsapp_number'] ?? '').toString(),
      whatsappCtaText: (json['whatsapp_cta_text'] ?? '').toString(),
      emailPrimary: (json['email_primary'] ?? '').toString(),
      emailSales: json['email_sales']?.toString(),
      emailResponseNote: json['email_response_note']?.toString(),
      addressLine1: (json['address_line1'] ?? '').toString(),
      addressLine2: (json['address_line2'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      workingHours: (json['working_hours'] ?? '').toString(),
      mapLat: _toDouble(json['map_lat']),
      mapLng: _toDouble(json['map_lng']),
      mapDirectionsUrl: (json['map_directions_url'] ?? '').toString(),
      mapEmbedUrl: json['map_embed_url']?.toString(),
      locationTitle: (json['location_title'] ?? '').toString(),
      locationSummary: (json['location_summary'] ?? '').toString(),
      locationImageUrl: json['location_image_url']?.toString(),
      locationHighlights: highlights,
      catalogueTitle: (json['catalogue_title'] ?? '').toString(),
      catalogueImageUrl: json['catalogue_image_url']?.toString(),
      catalogueUrl: (json['catalogue_url'] ?? '').toString(),
      factoryTourUrl: (json['factory_tour_url'] ?? '').toString(),
      headerCtaLabel: (json['header_cta_label'] ?? 'Enquire Now').toString(),
      socialFacebook: json['social_facebook']?.toString(),
      socialInstagram: json['social_instagram']?.toString(),
      socialLinkedin: json['social_linkedin']?.toString(),
      socialYoutube: json['social_youtube']?.toString(),
      privacyUrl: json['privacy_url']?.toString(),
      termsUrl: json['terms_url']?.toString(),
    );
  }
}

class NavItem {
  const NavItem({
    required this.id,
    required this.label,
    required this.route,
    required this.sortOrder,
    required this.showInHeader,
    required this.showInFooter,
  });

  final int id;
  final String label;
  final String route;
  final int sortOrder;
  final bool showInHeader;
  final bool showInFooter;

  factory NavItem.fromJson(Map<String, dynamic> json) {
    return NavItem(
      id: _toInt(json['id']),
      label: (json['label'] ?? '').toString(),
      route: (json['route'] ?? '/').toString(),
      sortOrder: _toInt(json['sort_order']),
      showInHeader: json['show_in_header'] == true,
      showInFooter: json['show_in_footer'] == true,
    );
  }
}

class HeroHighlight {
  const HeroHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String icon;
  final String title;
  final String subtitle;

  factory HeroHighlight.fromJson(Map<String, dynamic> json) {
    return HeroHighlight(
      icon: (json['icon'] ?? 'verified').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
    );
  }
}

class PageHero {
  const PageHero({
    required this.pageKey,
    this.eyebrow,
    required this.titleWhite,
    this.titleGreen,
    this.titleOrange,
    required this.subtitle,
    this.breadcrumb,
    required this.backgroundImageUrl,
    this.insetImageUrl,
    this.primaryCtaLabel,
    this.primaryCtaRoute,
    this.secondaryCtaLabel,
    this.secondaryCtaRoute,
    required this.highlights,
  });

  final String pageKey;
  final String? eyebrow;
  final String titleWhite;
  final String? titleGreen;
  final String? titleOrange;
  final String subtitle;
  final String? breadcrumb;
  final String backgroundImageUrl;
  final String? insetImageUrl;
  final String? primaryCtaLabel;
  final String? primaryCtaRoute;
  final String? secondaryCtaLabel;
  final String? secondaryCtaRoute;
  final List<HeroHighlight> highlights;

  factory PageHero.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['highlights'];
    final highlights = rawHighlights is List
        ? rawHighlights
            .whereType<Map<String, dynamic>>()
            .map(HeroHighlight.fromJson)
            .toList()
        : <HeroHighlight>[];

    return PageHero(
      pageKey: (json['page_key'] ?? '').toString(),
      eyebrow: json['eyebrow']?.toString(),
      titleWhite: (json['title_white'] ?? '').toString(),
      titleGreen: json['title_green']?.toString(),
      titleOrange: json['title_orange']?.toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      breadcrumb: json['breadcrumb']?.toString(),
      backgroundImageUrl: (json['background_image_url'] ?? '').toString(),
      insetImageUrl: json['inset_image_url']?.toString(),
      primaryCtaLabel: json['primary_cta_label']?.toString(),
      primaryCtaRoute: json['primary_cta_route']?.toString(),
      secondaryCtaLabel: json['secondary_cta_label']?.toString(),
      secondaryCtaRoute: json['secondary_cta_route']?.toString(),
      highlights: highlights,
    );
  }
}

class TrustBadge {
  const TrustBadge({
    required this.id,
    required this.sectionKey,
    required this.iconName,
    required this.title,
    this.subtitle,
    required this.accentColor,
    required this.sortOrder,
  });

  final int id;
  final String sectionKey;
  final String iconName;
  final String title;
  final String? subtitle;
  final String accentColor;
  final int sortOrder;

  factory TrustBadge.fromJson(Map<String, dynamic> json) {
    return TrustBadge(
      id: _toInt(json['id']),
      sectionKey: (json['section_key'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'verified').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: json['subtitle']?.toString(),
      accentColor: (json['accent_color'] ?? 'green').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class ProductItem {
  const ProductItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.category,
    required this.grade,
    required this.thicknessRange,
    required this.thicknessOptions,
    required this.finishOptions,
    required this.shortTagline,
    required this.highlightText,
    required this.highlightIcon,
    required this.description,
    required this.pricePerSqft,
    required this.priceUnit,
    this.badgeLabel,
    this.badgeColor,
    required this.imageUrl,
    required this.isFeatured,
    required this.showInFooter,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String slug;
  final String category;
  final String grade;
  final String thicknessRange;
  final List<String> thicknessOptions;
  final List<String> finishOptions;
  final String shortTagline;
  final String highlightText;
  final String highlightIcon;
  final String description;
  final double pricePerSqft;
  final String priceUnit;
  final String? badgeLabel;
  final String? badgeColor;
  final String imageUrl;
  final bool isFeatured;
  final bool showInFooter;
  final int sortOrder;

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      thicknessRange: (json['thickness_range'] ?? '').toString(),
      thicknessOptions: _toStringList(json['thickness_options']),
      finishOptions: _toStringList(json['finish_options']),
      shortTagline: (json['short_tagline'] ?? '').toString(),
      highlightText: (json['highlight_text'] ?? '').toString(),
      highlightIcon: (json['highlight_icon'] ?? 'verified').toString(),
      description: (json['description'] ?? '').toString(),
      pricePerSqft: _toDouble(json['price_per_sqft']),
      priceUnit: (json['price_unit'] ?? '/ sq.ft onwards').toString(),
      badgeLabel: json['badge_label']?.toString(),
      badgeColor: json['badge_color']?.toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      isFeatured: json['is_featured'] == true,
      showInFooter: json['show_in_footer'] == true,
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class PriceListItem {
  const PriceListItem({
    required this.id,
    this.productId,
    required this.productName,
    required this.category,
    required this.subtitle,
    required this.grade,
    required this.gradeColor,
    required this.thicknessLabel,
    required this.sizeFeet,
    required this.pricePerSheet,
    required this.pricePerSqft,
    required this.stockStatus,
    required this.imageUrl,
    required this.sortOrder,
  });

  final int id;
  final int? productId;
  final String productName;
  final String category;
  final String subtitle;
  final String grade;
  final String gradeColor;
  final String thicknessLabel;
  final String sizeFeet;
  final double pricePerSheet;
  final double pricePerSqft;
  final String stockStatus;
  final String imageUrl;
  final int sortOrder;

  factory PriceListItem.fromJson(Map<String, dynamic> json) {
    return PriceListItem(
      id: _toInt(json['id']),
      productId: json['product_id'] != null ? _toInt(json['product_id']) : null,
      productName: (json['product_name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      gradeColor: (json['grade_color'] ?? 'green').toString(),
      thicknessLabel: (json['thickness_label'] ?? '').toString(),
      sizeFeet: (json['size_feet'] ?? '').toString(),
      pricePerSheet: _toDouble(json['price_per_sheet']),
      pricePerSqft: _toDouble(json['price_per_sqft']),
      stockStatus: (json['stock_status'] ?? 'In Stock').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class CompanyStat {
  const CompanyStat({
    required this.id,
    required this.sectionKey,
    required this.valueText,
    required this.label,
    this.subtitle,
    required this.accentColor,
    required this.sortOrder,
  });

  final int id;
  final String sectionKey;
  final String valueText;
  final String label;
  final String? subtitle;
  final String accentColor;
  final int sortOrder;

  factory CompanyStat.fromJson(Map<String, dynamic> json) {
    return CompanyStat(
      id: _toInt(json['id']),
      sectionKey: (json['section_key'] ?? '').toString(),
      valueText: (json['value_text'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      subtitle: json['subtitle']?.toString(),
      accentColor: (json['accent_color'] ?? 'orange').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class AboutSection {
  const AboutSection({
    required this.sectionKey,
    this.eyebrow,
    required this.title,
    this.titleHighlight,
    this.subtitle,
    this.body,
    this.secondaryBody,
    this.imageUrl,
    this.insetImageUrl,
    this.badgeText,
    this.signatureText,
    this.ctaLabel,
    this.ctaRoute,
    this.secondaryCtaLabel,
    this.secondaryCtaRoute,
    required this.items,
  });

  final String sectionKey;
  final String? eyebrow;
  final String title;
  final String? titleHighlight;
  final String? subtitle;
  final String? body;
  final String? secondaryBody;
  final String? imageUrl;
  final String? insetImageUrl;
  final String? badgeText;
  final String? signatureText;
  final String? ctaLabel;
  final String? ctaRoute;
  final String? secondaryCtaLabel;
  final String? secondaryCtaRoute;
  final List<dynamic> items;

  factory AboutSection.fromJson(Map<String, dynamic> json) {
    return AboutSection(
      sectionKey: (json['section_key'] ?? '').toString(),
      eyebrow: json['eyebrow']?.toString(),
      title: (json['title'] ?? '').toString(),
      titleHighlight: json['title_highlight']?.toString(),
      subtitle: json['subtitle']?.toString(),
      body: json['body']?.toString(),
      secondaryBody: json['secondary_body']?.toString(),
      imageUrl: json['image_url']?.toString(),
      insetImageUrl: json['inset_image_url']?.toString(),
      badgeText: json['badge_text']?.toString(),
      signatureText: json['signature_text']?.toString(),
      ctaLabel: json['cta_label']?.toString(),
      ctaRoute: json['cta_route']?.toString(),
      secondaryCtaLabel: json['secondary_cta_label']?.toString(),
      secondaryCtaRoute: json['secondary_cta_route']?.toString(),
      items: json['items'] is List ? List<dynamic>.from(json['items'] as List) : const [],
    );
  }
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.imageUrl,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String role;
  final String imageUrl;
  final int sortOrder;

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: _toInt(json['id']),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class ManufacturingStage {
  const ManufacturingStage({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.highlightLabel,
    required this.highlightIcon,
    required this.imageUrl,
  });

  final int id;
  final int stepNumber;
  final String title;
  final String description;
  final String highlightLabel;
  final String highlightIcon;
  final String imageUrl;

  factory ManufacturingStage.fromJson(Map<String, dynamic> json) {
    return ManufacturingStage(
      id: _toInt(json['id']),
      stepNumber: _toInt(json['step_number']),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      highlightLabel: (json['highlight_label'] ?? '').toString(),
      highlightIcon: (json['highlight_icon'] ?? 'verified').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
    );
  }
}

class ManufacturingHighlight {
  const ManufacturingHighlight({
    required this.id,
    required this.sectionKey,
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.accentColor,
    required this.sortOrder,
  });

  final int id;
  final String sectionKey;
  final String title;
  final String subtitle;
  final String iconName;
  final String accentColor;
  final int sortOrder;

  factory ManufacturingHighlight.fromJson(Map<String, dynamic> json) {
    return ManufacturingHighlight(
      id: _toInt(json['id']),
      sectionKey: (json['section_key'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'verified').toString(),
      accentColor: (json['accent_color'] ?? 'green').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class GalleryItem {
  const GalleryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.description,
    required this.imageUrl,
    required this.sortOrder,
  });

  final int id;
  final String title;
  final String subtitle;
  final String category;
  final String? description;
  final String imageUrl;
  final int sortOrder;

  factory GalleryItem.fromJson(Map<String, dynamic> json) {
    return GalleryItem(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      description: json['description']?.toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class EnquirySubmission {
  const EnquirySubmission({
    required this.enquiryType,
    required this.fullName,
    required this.phone,
    this.email,
    this.cityState,
    this.interestedIn,
    this.sizeQuantity,
    this.message,
    this.agreedToContact = true,
    required this.sourcePage,
  });

  final String enquiryType;
  final String fullName;
  final String phone;
  final String? email;
  final String? cityState;
  final String? interestedIn;
  final String? sizeQuantity;
  final String? message;
  final bool agreedToContact;
  final String sourcePage;

  Map<String, dynamic> toJson() {
    final cleanEmail = SecurityGuard.sanitizeText(
      email,
      maxLength: SecurityGuard.maxEmailLength,
    );
    final cleanCity = SecurityGuard.sanitizeText(
      cityState,
      maxLength: SecurityGuard.maxShortFieldLength,
    );
    final cleanInterest = SecurityGuard.sanitizeText(
      interestedIn,
      maxLength: SecurityGuard.maxShortFieldLength,
    );
    final cleanSize = SecurityGuard.sanitizeText(
      sizeQuantity,
      maxLength: SecurityGuard.maxShortFieldLength,
    );
    final cleanMsg = SecurityGuard.sanitizeText(
      message,
      maxLength: SecurityGuard.maxMessageLength,
    );
    return {
      'enquiry_type': enquiryType,
      'full_name': SecurityGuard.sanitizeText(
        fullName,
        maxLength: SecurityGuard.maxNameLength,
      ),
      'phone': SecurityGuard.sanitizePhone(phone),
      if (cleanEmail.isNotEmpty) 'email': cleanEmail,
      if (cleanCity.isNotEmpty) 'city_state': cleanCity,
      if (cleanInterest.isNotEmpty) 'interested_in': cleanInterest,
      if (cleanSize.isNotEmpty) 'size_quantity': cleanSize,
      if (cleanMsg.isNotEmpty) 'message': cleanMsg,
      'agreed_to_contact': agreedToContact,
      'source_page': SecurityGuard.sanitizeText(sourcePage, maxLength: 60),
    };
  }
}

class JobOpening {
  const JobOpening({
    required this.id,
    required this.title,
    required this.department,
    required this.location,
    required this.employmentType,
    required this.experienceRequired,
    required this.summary,
    required this.responsibilities,
    required this.requirements,
    required this.isUrgent,
    required this.sortOrder,
  });

  final int id;
  final String title;
  final String department;
  final String location;
  final String employmentType;
  final String experienceRequired;
  final String summary;
  final List<String> responsibilities;
  final List<String> requirements;
  final bool isUrgent;
  final int sortOrder;

  factory JobOpening.fromJson(Map<String, dynamic> json) {
    return JobOpening(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      employmentType: (json['employment_type'] ?? 'Full-Time').toString(),
      experienceRequired: (json['experience_required'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      responsibilities: _toStringList(json['responsibilities']),
      requirements: _toStringList(json['requirements']),
      isUrgent: json['is_urgent'] == true,
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class CareerApplicationSubmission {
  const CareerApplicationSubmission({
    this.jobId,
    required this.jobTitle,
    required this.fullName,
    required this.email,
    required this.phone,
    this.currentCity,
    this.experienceYears,
    this.resumeLink,
    this.coverNote,
  });

  final int? jobId;
  final String jobTitle;
  final String fullName;
  final String email;
  final String phone;
  final String? currentCity;
  final String? experienceYears;
  final String? resumeLink;
  final String? coverNote;

  Map<String, dynamic> toJson() {
    final cleanCity = SecurityGuard.sanitizeText(
      currentCity,
      maxLength: SecurityGuard.maxShortFieldLength,
    );
    final cleanExp = SecurityGuard.sanitizeText(
      experienceYears,
      maxLength: 60,
    );
    final cleanResume = SecurityGuard.sanitizeText(
      resumeLink,
      maxLength: SecurityGuard.maxUrlLength,
    );
    final cleanNote = SecurityGuard.sanitizeText(
      coverNote,
      maxLength: SecurityGuard.maxMessageLength,
    );
    return {
      if (jobId != null) 'job_id': jobId,
      'job_title': SecurityGuard.sanitizeText(
        jobTitle,
        maxLength: SecurityGuard.maxShortFieldLength,
      ),
      'full_name': SecurityGuard.sanitizeText(
        fullName,
        maxLength: SecurityGuard.maxNameLength,
      ),
      'email': SecurityGuard.sanitizeText(
        email,
        maxLength: SecurityGuard.maxEmailLength,
      ),
      'phone': SecurityGuard.sanitizePhone(phone),
      if (cleanCity.isNotEmpty) 'current_city': cleanCity,
      if (cleanExp.isNotEmpty) 'experience_years': cleanExp,
      if (cleanResume.isNotEmpty) 'resume_link': cleanResume,
      if (cleanNote.isNotEmpty) 'cover_note': cleanNote,
    };
  }
}

class SiteBundle {
  const SiteBundle({
    required this.shell,
    required this.heroes,
    required this.badgesBySection,
    required this.products,
    required this.priceListItems,
    required this.statsBySection,
    required this.aboutSections,
    required this.teamMembers,
    required this.manufacturingStages,
    required this.manufacturingHighlights,
    required this.galleryItems,
    required this.jobOpenings,
  });

  final SiteShellData shell;
  final Map<String, PageHero> heroes;
  final Map<String, List<TrustBadge>> badgesBySection;
  final List<ProductItem> products;
  final List<PriceListItem> priceListItems;
  final Map<String, List<CompanyStat>> statsBySection;
  final Map<String, AboutSection> aboutSections;
  final List<TeamMember> teamMembers;
  final List<ManufacturingStage> manufacturingStages;
  final List<ManufacturingHighlight> manufacturingHighlights;
  final List<GalleryItem> galleryItems;
  final List<JobOpening> jobOpenings;

  PageHero? heroFor(String key) => heroes[key];
  List<TrustBadge> badgesFor(String section) =>
      badgesBySection[section] ?? const [];
  List<CompanyStat> statsFor(String section) =>
      statsBySection[section] ?? const [];
}

class SiteShellData {
  const SiteShellData({
    required this.settings,
    required this.navItems,
    required this.footerTrustBadges,
    required this.footerProducts,
  });

  final SiteSettings settings;
  final List<NavItem> navItems;
  final List<TrustBadge> footerTrustBadges;
  final List<ProductItem> footerProducts;

  List<NavItem> get headerNavItems =>
      navItems.where((n) => n.showInHeader).toList();

  List<NavItem> get footerNavItems =>
      navItems.where((n) => n.showInFooter).toList();
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0.0;
}

List<String> _toStringList(dynamic v) {
  if (v is List) {
    return v.map((e) => e.toString()).toList();
  }
  return const [];
}
