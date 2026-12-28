class SecurityGuard {
  SecurityGuard._();

  static const int maxNameLength = 100;
  static const int maxEmailLength = 150;
  static const int maxPhoneLength = 20;
  static const int maxShortFieldLength = 140;
  static const int maxMessageLength = 1500;
  static const int maxUrlLength = 400;

  static final List<DateTime> _submissionTimestamps = [];
  static const Duration _cooldown = Duration(seconds: 12);
  static const Duration _window = Duration(minutes: 10);
  static const int _maxPerWindow = 5;

  /// Ensures all outbound API requests strictly target the pinned HTTPS host.
  static void assertSafeApiUri(Uri uri, String allowedBaseUrl) {
    final allowed = Uri.parse(allowedBaseUrl);
    if (uri.scheme != 'https' || uri.host != allowed.host) {
      throw const SecurityException('Blocked untrusted outbound endpoint.');
    }
  }

  /// Strips control chars and potential HTML/script angle-bracket payloads.
  static String sanitizeText(String? input, {int maxLength = 250}) {
    if (input == null) return '';
    var cleaned = input
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .trim();
    if (cleaned.length > maxLength) {
      cleaned = cleaned.substring(0, maxLength);
    }
    return cleaned;
  }

  static String sanitizePhone(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^0-9+\-\s()]'), '').trim();
    return cleaned.length > maxPhoneLength
        ? cleaned.substring(0, maxPhoneLength)
        : cleaned;
  }

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || trimmed.length > maxEmailLength) return false;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 7 && digits.length <= 15;
  }

  /// Validates external URLs before launching (blocks javascript:, data:, file:).
  static Uri? parseSafeExternalUri(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed.length > maxUrlLength) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    const allowedSchemes = {'https', 'tel', 'mailto'};
    if (!allowedSchemes.contains(uri.scheme.toLowerCase())) {
      return null;
    }
    return uri;
  }

  /// Allows iframe embeds strictly from Google Maps HTTPS hosts.
  static String? sanitizeMapEmbedUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https') return null;
    const allowedHosts = {'maps.google.com', 'www.google.com'};
    if (!allowedHosts.contains(uri.host.toLowerCase())) return null;
    return uri.toString();
  }

  /// Validates optional resume/portfolio links (must be HTTPS).
  static String? validateOptionalHttpsUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
      return 'Please enter a valid https:// link';
    }
    if (rawUrl.trim().length > maxUrlLength) {
      return 'URL is too long';
    }
    return null;
  }

  /// Enforces anti-spam cooldown & sliding-window submission rate limiting.
  static void checkSubmissionRateLimit() {
    final now = DateTime.now();
    _submissionTimestamps.removeWhere((t) => now.difference(t) > _window);

    if (_submissionTimestamps.isNotEmpty) {
      final elapsed = now.difference(_submissionTimestamps.last);
      if (elapsed < _cooldown) {
        final waitSec = (_cooldown - elapsed).inSeconds + 1;
        throw SecurityException(
          'Please wait $waitSec seconds before submitting again.',
        );
      }
    }
    if (_submissionTimestamps.length >= _maxPerWindow) {
      throw const SecurityException(
        'Too many submissions in a short time. Please try again in a few minutes or call us directly.',
      );
    }
    _submissionTimestamps.add(now);
  }
}

class SecurityException implements Exception {
  const SecurityException(this.message);
  final String message;

  @override
  String toString() => message;
}
