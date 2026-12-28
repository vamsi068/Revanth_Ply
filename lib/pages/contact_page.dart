import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../data/supabase_api.dart';
import '../theme/app_theme.dart';
import '../widgets/google_map_embed.dart';
import '../widgets/shared_components.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String? _interestedIn;
  bool _agreed = true;
  bool _submitting = false;
  String? _successMsg;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      setState(() => _errorMsg = 'Please agree to be contacted regarding your enquiry.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorMsg = null;
      _successMsg = null;
    });

    try {
      await SupabaseApi.instance.submitEnquiry(
        EnquirySubmission(
          enquiryType: 'contact',
          fullName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          email: _emailCtrl.text,
          cityState: _cityCtrl.text,
          interestedIn: _interestedIn,
          message: _messageCtrl.text,
          agreedToContact: _agreed,
          sourcePage: 'contact',
        ),
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _successMsg =
              'Thank you! Your message has been saved and our team will respond within 24 hours.';
          _nameCtrl.clear();
          _phoneCtrl.clear();
          _emailCtrl.clear();
          _cityCtrl.clear();
          _messageCtrl.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorMsg = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final settings = widget.bundle.shell.settings;
    final hero = widget.bundle.heroFor('contact');

    final enquiryOptions = {
      ...widget.bundle.products.map((p) => p.category),
      'Dealership Enquiry',
      'Bulk Order / Project Supply',
      'General Support',
    }.toList();

    return Column(
      children: [
        // 1. Hero Banner
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 230,
            onNavigate: widget.onNavigate,
          ),

        // 2. Contact Form + Right Info Stack + Map/Location Row
        CenteredContainer(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 24,
            vertical: 34,
          ),
          child: Column(
            children: [
              if (isCompact)
                Column(
                  children: [
                    _buildFormCard(enquiryOptions, isCompact),
                    const SizedBox(height: 22),
                    _buildInfoCards(settings),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 66,
                      child: _buildFormCard(enquiryOptions, isCompact),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 34,
                      child: _buildInfoCards(settings),
                    ),
                  ],
                ),
              const SizedBox(height: 26),

              // 3. Location Map + Our Location Dark Card
              if (isCompact)
                Column(
                  children: [
                    _buildMapCard(settings),
                    const SizedBox(height: 20),
                    _buildOurLocationCard(settings),
                  ],
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 66, child: _buildMapCard(settings)),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 34,
                        child: _buildOurLocationCard(settings),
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

  Widget _buildFormCard(List<String> enquiryOptions, bool isCompact) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandOrangeSoft,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SEND A MESSAGE',
                style: TextStyle(
                  color: AppColors.brandOrangeDark,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Let\'s Build Something Strong Together',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fill the form below and our team will get back to you within 24 hours.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 22),

            // Row 1: Name + Phone
            if (isCompact) ...[
              _buildLabeledField(
                label: 'Your Name *',
                child: TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter your full name',
                    prefixIcon: Icon(Icons.person_outline, size: 18),
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Please enter your name'
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              _buildLabeledField(
                label: 'Phone Number *',
                child: TextFormField(
                  controller: _phoneCtrl,
                  decoration: InputDecoration(
                    hintText: widget.bundle.shell.settings.phonePrimary,
                    prefixIcon: const Icon(Icons.phone_android_outlined, size: 18),
                  ),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Please enter a valid phone number'
                      : null,
                ),
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildLabeledField(
                      label: 'Your Name *',
                      child: TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Enter your full name',
                          prefixIcon: Icon(Icons.person_outline, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Please enter your name'
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildLabeledField(
                      label: 'Phone Number *',
                      child: TextFormField(
                        controller: _phoneCtrl,
                        decoration: InputDecoration(
                          hintText: widget.bundle.shell.settings.phonePrimary,
                          prefixIcon:
                              const Icon(Icons.phone_android_outlined, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().length < 7)
                            ? 'Please enter a valid phone number'
                            : null,
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 14),

            // Row 2: Email + City/State
            if (isCompact) ...[
              _buildLabeledField(
                label: 'Email Address *',
                child: TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter your email address',
                    prefixIcon: Icon(Icons.email_outlined, size: 18),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              _buildLabeledField(
                label: 'City / State',
                child: TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Vizianagaram, Andhra Pradesh',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                  ),
                ),
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildLabeledField(
                      label: 'Email Address *',
                      child: TextFormField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Enter your email address',
                          prefixIcon: Icon(Icons.email_outlined, size: 18),
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Enter a valid email'
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildLabeledField(
                      label: 'City / State',
                      child: TextFormField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Vizianagaram, Andhra Pradesh',
                          prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 14),
            _buildLabeledField(
              label: 'I\'m Interested In',
              child: DropdownButtonFormField<String>(
                initialValue: _interestedIn,
                decoration: const InputDecoration(
                  hintText: 'Select Product / Enquiry Type',
                ),
                items: enquiryOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _interestedIn = v),
              ),
            ),

            const SizedBox(height: 14),
            _buildLabeledField(
              label: 'Your Message *',
              child: TextFormField(
                controller: _messageCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                      'Tell us about your requirement (e.g. Plywood sheets quantity, delivery location, dealership enquiry...)',
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Please describe your requirement'
                    : null,
              ),
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                Checkbox(
                  value: _agreed,
                  activeColor: AppColors.brandOrange,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                ),
                Expanded(
                  child: Text(
                    'I agree to be contacted by ${widget.bundle.shell.settings.brandName} ${widget.bundle.shell.settings.brandHighlight} regarding my enquiry.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textBody,
                    ),
                  ),
                ),
                const Text(
                  '* Required fields',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
              ],
            ),

            if (_successMsg != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.brandGreenSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.brandGreen),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: AppColors.brandGreenDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _successMsg!,
                        style: const TextStyle(
                          color: AppColors.brandGreenDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_errorMsg != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Text(
                  _errorMsg!,
                  style: TextStyle(color: Colors.red.shade800, fontSize: 12.5),
                ),
              ),
            ],

            const SizedBox(height: 18),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OrangeGradientButton(
                  label: 'Send Message',
                  leadingIcon: Icons.send_rounded,
                  trailingIcon: Icons.arrow_forward_rounded,
                  borderRadius: 10,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.brandGreen,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your information is safe with us.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          'We respect your privacy.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildInfoCards(SiteSettings settings) {
    return Column(
      children: [
        _ContactInfoCard(
          icon: Icons.location_on_rounded,
          iconBg: AppColors.brandGreenSoft,
          iconColor: AppColors.brandGreen,
          title: 'Visit Our Office',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${settings.addressLine1}\n${settings.addressLine2}\n${settings.country}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textBody,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => UrlHelper.open(settings.mapDirectionsUrl),
                  child: const Text(
                    'Get Directions →',
                    style: TextStyle(
                      color: AppColors.brandOrangeDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ContactInfoCard(
          icon: Icons.phone_rounded,
          iconBg: AppColors.brandOrange,
          iconColor: Colors.white,
          title: 'Call Us',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => UrlHelper.open(
                    'tel:${settings.phonePrimary.replaceAll(' ', '')}',
                  ),
                  child: Text(
                    settings.phonePrimary,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
              if (settings.phoneSecondary != null &&
                  settings.phoneSecondary!.isNotEmpty)
                Text(
                  settings.phoneSecondary!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                settings.workingHours,
                style:
                    const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ContactInfoCard(
          icon: Icons.chat_rounded,
          iconBg: AppColors.whatsappGreen,
          iconColor: Colors.white,
          title: 'WhatsApp Us',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                settings.whatsappCtaText,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textBody,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => UrlHelper.open(
                  'https://wa.me/${settings.whatsappNumber}',
                ),
                icon: const Icon(Icons.chat_bubble_outline, size: 15),
                label: const Text(
                  'Chat on WhatsApp',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whatsappGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ContactInfoCard(
          icon: Icons.email_rounded,
          iconBg: AppColors.brandOrange,
          iconColor: Colors.white,
          title: 'Email Us',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => UrlHelper.open('mailto:${settings.emailPrimary}'),
                  child: Text(
                    settings.emailPrimary,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
              if (settings.emailSales != null && settings.emailSales!.isNotEmpty)
                Text(
                  settings.emailSales!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBody,
                  ),
                ),
              if (settings.emailResponseNote != null) ...[
                const SizedBox(height: 4),
                Text(
                  settings.emailResponseNote!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapCard(SiteSettings settings) {
    final embedUrl = (settings.mapEmbedUrl != null &&
            settings.mapEmbedUrl!.trim().isNotEmpty)
        ? settings.mapEmbedUrl!
        : 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d506.2766768526025!2d83.4647207400553!3d18.380739864348136!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3a3b8d09b7db0265%3A0xb774b8bd4c45656f!2sRevanth%20ply!5e0!3m2!1sen!2sin!4v1798453087129!5m2!1sen!2sin';

    return Container(
      height: 310,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEBE4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: GoogleMapEmbed(
        embedUrl: embedUrl,
        directionsUrl: settings.mapDirectionsUrl,
        brandLabel: '${settings.brandName} ${settings.brandHighlight}',
        title: '${settings.brandName} ${settings.brandHighlight} Location',
      ),
    );
  }

  Widget _buildOurLocationCard(SiteSettings settings) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkBg,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if ((settings.locationImageUrl ?? '').isNotEmpty ||
              widget.bundle.shell.footerProducts.isNotEmpty)
            Positioned.fill(
              child: NetworkPhoto(
                url: settings.locationImageUrl ??
                    widget.bundle.shell.footerProducts.first.imageUrl,
              ),
            ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xF017120E),
                    const Color(0xCC24180F),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  settings.locationTitle,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  settings.locationSummary,
                  style: const TextStyle(
                    color: Color(0xFFDAD5CE),
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                for (final item in settings.locationHighlights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(
                          AppIconMapper.resolve(item.icon),
                          color: AppColors.brandOrangeLight,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: AppColors.textLightMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 5),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}




