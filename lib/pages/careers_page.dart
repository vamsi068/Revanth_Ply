import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../data/supabase_api.dart';
import '../security/security_guard.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_components.dart';

class CareersPage extends StatefulWidget {
  const CareersPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  State<CareersPage> createState() => _CareersPageState();
}

class _CareersPageState extends State<CareersPage> {
  String _selectedDepartment = 'All Departments';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openApplicationDialog({JobOpening? job}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _JobApplicationDialog(
        shell: widget.bundle.shell,
        job: job,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 920;
    final hero = widget.bundle.heroFor('careers');
    final benefits = widget.bundle.badgesFor('careers_benefits');
    final jobs = widget.bundle.jobOpenings;
    final departments = [
      'All Departments',
      ...jobs.map((j) => j.department).toSet(),
    ];

    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredJobs = jobs.where((job) {
      if (_selectedDepartment != 'All Departments' &&
          job.department != _selectedDepartment) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${job.title} ${job.department} ${job.location} ${job.summary}'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // 1. Hero Banner
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 280,
            onNavigate: widget.onNavigate,
            rightWidget: hero.highlights.isNotEmpty
                ? Container(
                    constraints: const BoxConstraints(maxWidth: 360),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.46),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < hero.highlights.length; i++) ...[
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.brandGreen
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  AppIconMapper.resolve(
                                      hero.highlights[i].icon),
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

        // 2. Why Work With Us Benefits Strip
        if (benefits.isNotEmpty)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 18 : 28,
                vertical: 30,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: benefits.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: width >= 1000 ? 4 : (width >= 600 ? 2 : 1),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: width >= 1000 ? 2.4 : 3.2,
                ),
                itemBuilder: (ctx, i) {
                  final b = benefits[i];
                      final accent = AppIconMapper.resolveColor(b.accentColor);
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                AppIconMapper.resolve(b.iconName),
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    b.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  if (b.subtitle != null)
                                    Text(
                                      b.subtitle!,
                                      maxLines: 2,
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
                      );
                    },
                  ),
                ),
              ),

            // 3. Open Positions Section
            CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 42,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 16,
                    runSpacing: 14,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CURRENT OPENINGS',
                            style: TextStyle(
                              color: AppColors.brandOrange,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                              children: [
                                const TextSpan(text: 'Open '),
                                const TextSpan(
                                  text: 'Positions ',
                                  style: TextStyle(color: AppColors.brandGreen),
                                ),
                                TextSpan(
                                  text: '(${filteredJobs.length})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 240,
                        height: 40,
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Search role or department...',
                            prefixIcon: Icon(Icons.search_rounded, size: 18),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Department Filter Pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: departments.map((dept) {
                      final active = dept == _selectedDepartment;
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDepartment = dept),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.brandOrange
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? AppColors.brandOrange
                                    : AppColors.cardBorder,
                              ),
                            ),
                            child: Text(
                              dept,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    active ? Colors.white : AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  if (filteredJobs.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Center(
                        child: Text(
                          'No open positions match your filter. You can submit a general application below.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: filteredJobs
                          .map(
                            (job) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _JobOpeningCard(
                                job: job,
                                onApply: () => _openApplicationDialog(job: job),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                  const SizedBox(height: 24),

                  // General Application Dark Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isCompact ? 22 : 30),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg,
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A1714), Color(0xFF281C12)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 24,
                      runSpacing: 16,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DON\'T SEE YOUR EXACT ROLE?',
                                style: TextStyle(
                                  color: AppColors.brandOrangeLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Send Us Your Resume Anyway',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'We are always looking for dedicated talent across manufacturing, quality control, logistics, and sales. Apply online or email ${widget.bundle.shell.settings.emailPrimary}.',
                                style: const TextStyle(
                                  color: AppColors.textLightMuted,
                                  fontSize: 13.5,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OrangeGradientButton(
                          label: 'Submit General Application',
                          trailingIcon: Icons.arrow_forward_rounded,
                          borderRadius: 8,
                          onPressed: () => _openApplicationDialog(),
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

class _JobOpeningCard extends StatefulWidget {
  const _JobOpeningCard({required this.job, required this.onApply});

  final JobOpening job;
  final VoidCallback onApply;

  @override
  State<_JobOpeningCard> createState() => _JobOpeningCardState();
}

class _JobOpeningCardState extends State<_JobOpeningCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 720;

          final headerInfo = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandGreenSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      job.department,
                      style: const TextStyle(
                        color: AppColors.brandGreenDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softSurface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      job.employmentType,
                      style: const TextStyle(
                        color: AppColors.textBody,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (job.isUrgent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandOrangeSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'IMMEDIATE HIRING',
                        style: TextStyle(
                          color: AppColors.brandOrangeDark,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                job.title,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 15, color: AppColors.brandOrange),
                      const SizedBox(width: 5),
                      Text(
                        job.location,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.work_outline_rounded,
                          size: 15, color: AppColors.brandGreen),
                      const SizedBox(width: 5),
                      Text(
                        'Experience: ${job.experienceRequired}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );

          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textDark,
                ),
                label: Text(
                  _expanded ? 'Hide Details' : 'View Details',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OrangeGradientButton(
                label: 'Apply Now',
                trailingIcon: Icons.arrow_forward_rounded,
                borderRadius: 8,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                onPressed: widget.onApply,
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isNarrow) ...[
                headerInfo,
                const SizedBox(height: 14),
                actions,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: headerInfo),
                    const SizedBox(width: 20),
                    actions,
                  ],
                ),
              const SizedBox(height: 12),
              Text(
                job.summary,
                style: const TextStyle(
                  color: AppColors.textBody,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              if (_expanded) ...[
                const Divider(height: 26, color: AppColors.divider),
                if (isNarrow)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BulletList(
                        heading: 'Key Responsibilities',
                        items: job.responsibilities,
                        iconColor: AppColors.brandOrange,
                      ),
                      const SizedBox(height: 16),
                      _BulletList(
                        heading: 'Requirements',
                        items: job.requirements,
                        iconColor: AppColors.brandGreen,
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _BulletList(
                          heading: 'Key Responsibilities',
                          items: job.responsibilities,
                          iconColor: AppColors.brandOrange,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _BulletList(
                          heading: 'Requirements',
                          items: job.requirements,
                          iconColor: AppColors.brandGreen,
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({
    required this.heading,
    required this.items,
    required this.iconColor,
  });

  final String heading;
  final List<String> items;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 15, color: iconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textBody,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _JobApplicationDialog extends StatefulWidget {
  const _JobApplicationDialog({required this.shell, this.job});

  final SiteShellData shell;
  final JobOpening? job;

  @override
  State<_JobApplicationDialog> createState() => _JobApplicationDialogState();
}

class _JobApplicationDialogState extends State<_JobApplicationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _resumeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late final TextEditingController _roleCtrl;

  bool _submitting = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _roleCtrl = TextEditingController(
      text: widget.job?.title ?? 'General Application',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _expCtrl.dispose();
    _resumeCtrl.dispose();
    _noteCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await SupabaseApi.instance.submitCareerApplication(
        CareerApplicationSubmission(
          jobId: widget.job?.id,
          jobTitle: _roleCtrl.text,
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
          currentCity: _cityCtrl.text,
          experienceYears: _expCtrl.text,
          resumeLink: _resumeCtrl.text,
          coverNote: _noteCtrl.text,
        ),
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _submitted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _submitted
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.brandGreenSoft,
                      child: Icon(
                        Icons.check_rounded,
                        color: AppColors.brandGreen,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Application Received!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thank you for applying for "${_roleCtrl.text}". Our HR team at ${widget.shell.settings.brandName} ${widget.shell.settings.brandHighlight} will review your profile and get in touch.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textBody,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    OrangeGradientButton(
                      label: 'Done',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CAREER APPLICATION',
                                    style: TextStyle(
                                      color: AppColors.brandOrange,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.job?.title ?? 'General Application',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (widget.job == null) ...[
                          TextFormField(
                            controller: _roleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Position / Area of Interest *',
                              prefixIcon: Icon(Icons.work_outline, size: 18),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter role'
                                : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            prefixIcon: Icon(Icons.person_outline, size: 18),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter your full name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _phoneCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Phone Number *',
                                  prefixIcon:
                                      Icon(Icons.phone_outlined, size: 18),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().length < 7)
                                        ? 'Valid phone required'
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _emailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address *',
                                  prefixIcon:
                                      Icon(Icons.email_outlined, size: 18),
                                ),
                                validator: (v) =>
                                    (v == null || !v.contains('@'))
                                        ? 'Valid email required'
                                        : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cityCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Current City',
                                  prefixIcon: Icon(
                                      Icons.location_on_outlined,
                                      size: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _expCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Total Experience',
                                  hintText: 'e.g. 3 Years',
                                  prefixIcon:
                                      Icon(Icons.timeline_outlined, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _resumeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Resume / Portfolio URL (https://...)',
                            prefixIcon: Icon(Icons.link_rounded, size: 18),
                          ),
                          validator: SecurityGuard.validateOptionalHttpsUrl,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _noteCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Brief Summary / Cover Note',
                            hintText:
                                'Tell us about your relevant experience...',
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        OrangeGradientButton(
                          label: 'Submit Application',
                          trailingIcon: Icons.send_rounded,
                          fullWidth: true,
                          borderRadius: 8,
                          isLoading: _submitting,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}


