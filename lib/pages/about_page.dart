import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_components.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 920;
    final hero = bundle.heroFor('about');
    final sections = bundle.aboutSections;
    final stats = bundle.statsFor('about');
    final team = bundle.teamMembers;
    final promiseBadges = bundle.badgesFor('about_promise');
    final story = sections['story'];
    final mission = sections['mission'];
    final vision = sections['vision'];
    final values = sections['values'];
    final quality = sections['quality'];
    final promise = sections['promise'];

    return Column(
      children: [
        // 1. Hero Banner
        if (hero != null)
          PageHeroBanner(
            hero: hero,
            minHeight: 300,
            onNavigate: onNavigate,
            rightWidget: hero.highlights.isNotEmpty
                ? Container(
                    width: 240,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star_rounded,
                                color: AppColors.brandOrangeLight, size: 18),
                            Icon(Icons.star_rounded,
                                color: AppColors.brandOrangeLight, size: 18),
                            Icon(Icons.star_rounded,
                                color: AppColors.brandOrangeLight, size: 18),
                            Icon(Icons.star_rounded,
                                color: AppColors.brandOrangeLight, size: 18),
                            Icon(Icons.star_rounded,
                                color: AppColors.brandOrangeLight, size: 18),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hero.highlights.first.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textLightMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          hero.highlights.first.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),

        // 2. Story Section ("Strong Sheets. Honest Craft. Real Value.")
        if (story != null)
          CenteredContainer(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 18 : 28,
              vertical: 48,
            ),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StoryImages(story: story),
                      const SizedBox(height: 28),
                      _StoryContent(
                        story: story,
                        onNavigate: onNavigate,
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 48, child: _StoryImages(story: story)),
                      const SizedBox(width: 40),
                      Expanded(
                        flex: 52,
                        child: _StoryContent(
                          story: story,
                          onNavigate: onNavigate,
                        ),
                      ),
                    ],
                  ),
          ),

        // 3. Dark 5-Column Stats Strip
        if (stats.isNotEmpty)
          Container(
            width: double.infinity,
            color: AppColors.darkBg,
            child: CenteredContainer(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: isCompact
                  ? Wrap(
                      spacing: 24,
                      runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: stats
                          .map((s) => _StatTile(stat: s))
                          .toList(),
                    )
                  : Row(
                      children: [
                        for (int i = 0; i < stats.length; i++) ...[
                          Expanded(child: _StatTile(stat: stats[i])),
                          if (i != stats.length - 1)
                            Container(
                              width: 1,
                              height: 54,
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                        ],
                      ],
                    ),
            ),
          ),

            // 4. Mission, Vision & Values
            CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 18 : 28,
                vertical: 48,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 42, height: 1, color: AppColors.cardBorder),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'WHAT DRIVES US',
                          style: TextStyle(
                            color: AppColors.brandOrange,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                      Container(width: 42, height: 1, color: AppColors.cardBorder),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                      children: [
                        TextSpan(text: 'Our Mission, Vision & '),
                        TextSpan(
                          text: 'Values',
                          style: TextStyle(color: AppColors.brandGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A dedicated team of engineers, craftsmen and quality experts who ensure every sheet meets the Revanth promise.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textBody, fontSize: 13.5),
                  ),
                  const SizedBox(height: 28),
                  if (isCompact)
                    Column(
                      children: [
                        if (mission != null) _PillarCard(section: mission),
                        const SizedBox(height: 16),
                        if (vision != null) _PillarCard(section: vision),
                        const SizedBox(height: 16),
                        if (values != null) _PillarCard(section: values),
                      ],
                    )
                  else
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (mission != null)
                            Expanded(child: _PillarCard(section: mission)),
                          const SizedBox(width: 18),
                          if (vision != null)
                            Expanded(child: _PillarCard(section: vision)),
                          const SizedBox(width: 18),
                          if (values != null)
                            Expanded(child: _PillarCard(section: values)),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // 5. Commitment to Quality + Leadership Team Dark Band
            Container(
              width: double.infinity,
              color: AppColors.darkBg,
              child: CenteredContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 18 : 28,
                  vertical: 46,
                ),
                child: isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (quality != null)
                            _QualityBlock(
                              quality: quality,
                              onNavigate: onNavigate,
                            ),
                          if (quality?.imageUrl != null &&
                              quality!.imageUrl!.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _QualityImageCard(quality: quality),
                          ],
                          const SizedBox(height: 28),
                          _TeamGrid(team: team, isCompact: true),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (quality != null)
                            Expanded(
                              flex: 32,
                              child: _QualityBlock(
                                quality: quality,
                                onNavigate: onNavigate,
                              ),
                            ),
                          if (quality?.imageUrl != null &&
                              quality!.imageUrl!.isNotEmpty) ...[
                            const SizedBox(width: 18),
                            Expanded(
                              flex: 16,
                              child: _QualityImageCard(quality: quality),
                            ),
                          ],
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 52,
                            child: _TeamGrid(team: team, isCompact: false),
                          ),
                        ],
                      ),
              ),
            ),

            // 6. Promise Banner
            if (promise != null)
              Container(
                width: double.infinity,
                color: AppColors.darkSurface,
                child: Stack(
                  children: [
                    if (promise.imageUrl != null)
                      Positioned.fill(
                        child: NetworkPhoto(url: promise.imageUrl!),
                      ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.85),
                              Colors.black.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                      ),
                    ),
                    CenteredContainer(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 18 : 28,
                        vertical: 34,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        runSpacing: 20,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (promise.eyebrow != null)
                                  Text(
                                    promise.eyebrow!,
                                    style: const TextStyle(
                                      color: AppColors.brandOrangeLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  promise.title,
                                  style: const TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (promise.subtitle != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    promise.subtitle!,
                                    style: const TextStyle(
                                      color: AppColors.textLightMuted,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                OrangeGradientButton(
                                  label: promise.ctaLabel ?? 'Get Our Catalogue',
                                  trailingIcon: Icons.download_rounded,
                                  borderRadius: 8,
                                  onPressed: () => onNavigate(
                                    promise.ctaRoute ?? '/price-list',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 22,
                            runSpacing: 14,
                            children: promiseBadges.map((b) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIconMapper.resolve(b.iconName),
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  const SizedBox(height: 6),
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

class _StoryImages extends StatelessWidget {
  const _StoryImages({required this.story});

  final AboutSection story;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: 24,
            right: 24,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: NetworkPhoto(
                url: story.imageUrl ?? '',
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          if (story.insetImageUrl != null && story.insetImageUrl!.isNotEmpty)
            Positioned(
              right: 0,
              bottom: 0,
              width: 240,
              height: 145,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: NetworkPhoto(
                  url: story.insetImageUrl!,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          if (story.badgeText != null && story.badgeText!.isNotEmpty)
            Positioned(
              left: -8,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.orangeGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44EB7A1C),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TRUSTED',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    Text(
                      story.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StoryContent extends StatelessWidget {
  const _StoryContent({required this.story, required this.onNavigate});

  final AboutSection story;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final bullets = story.items.whereType<Map<String, dynamic>>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (story.eyebrow != null)
          Text(
            story.eyebrow!,
            style: const TextStyle(
              color: AppColors.brandOrange,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.2,
            ),
            children: [
              TextSpan(text: '${story.title} '),
              if (story.titleHighlight != null)
                TextSpan(
                  text: story.titleHighlight,
                  style: const TextStyle(color: AppColors.brandGreen),
                ),
            ],
          ),
        ),
        if (story.body != null) ...[
          const SizedBox(height: 14),
          Text(
            story.body!,
            style: const TextStyle(
              color: AppColors.textBody,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
        if (story.secondaryBody != null) ...[
          const SizedBox(height: 10),
          Text(
            story.secondaryBody!,
            style: const TextStyle(
              color: AppColors.textBody,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
        if (bullets.isNotEmpty) ...[
          const SizedBox(height: 20),
          Wrap(
            spacing: 18,
            runSpacing: 14,
            children: bullets.map((item) {
              final accent = AppIconMapper.resolveColor(item['color']?.toString());
              return SizedBox(
                width: 240,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        AppIconMapper.resolve((item['icon'] ?? 'verified').toString()),
                        color: accent,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (item['title'] ?? '').toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            (item['subtitle'] ?? '').toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 24),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 24,
          runSpacing: 12,
          children: [
            if (story.ctaLabel != null)
              OrangeGradientButton(
                label: story.ctaLabel!,
                trailingIcon: Icons.arrow_forward_rounded,
                borderRadius: 8,
                onPressed: () => onNavigate(story.ctaRoute ?? '/manufacturing'),
              ),
            if (story.signatureText != null)
              Text(
                story.signatureText!,
                style: const TextStyle(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final CompanyStat stat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Text(
            stat.valueText,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: AppIconMapper.resolveColor(stat.accentColor),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (stat.subtitle != null && stat.subtitle!.isNotEmpty)
            Text(
              stat.subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textLightMuted,
                fontSize: 11.5,
              ),
            ),
        ],
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({required this.section});

  final AboutSection section;

  @override
  Widget build(BuildContext context) {
    final accent = AppIconMapper.resolveColor(section.badgeText);
    final iconName = section.items.isNotEmpty && section.items.first is Map
        ? ((section.items.first as Map)['icon'] ?? 'verified').toString()
        : 'verified';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    AppIconMapper.resolve(iconName),
                    color: accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        section.body ?? '',
                        style: const TextStyle(
                          color: AppColors.textBody,
                          fontSize: 13,
                          height: 1.55,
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

class _QualityBlock extends StatelessWidget {
  const _QualityBlock({required this.quality, required this.onNavigate});

  final AboutSection quality;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final checks = quality.items.map((e) => e.toString()).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (quality.eyebrow != null)
          Text(
            quality.eyebrow!,
            style: const TextStyle(
              color: AppColors.brandOrangeLight,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.25,
            ),
            children: [
              TextSpan(text: '${quality.title} '),
              if (quality.titleHighlight != null)
                TextSpan(
                  text: quality.titleHighlight,
                  style: const TextStyle(color: AppColors.brandGreen),
                ),
            ],
          ),
        ),
        if (quality.subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            quality.subtitle!,
            style: const TextStyle(
              color: AppColors.textLightMuted,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: checks.map((c) {
            return SizedBox(
              width: 210,
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.brandGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (quality.ctaLabel != null)
              DarkOutlineButton(
                label: quality.ctaLabel!,
                trailingIcon: Icons.arrow_forward_rounded,
                borderRadius: 8,
                onPressed: () =>
                    onNavigate(quality.ctaRoute ?? '/manufacturing'),
              ),
            if (quality.badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.brandOrange.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.brandOrangeLight,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      quality.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _QualityImageCard extends StatelessWidget {
  const _QualityImageCard({required this.quality});

  final AboutSection quality;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 225,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(url: quality.imageUrl ?? ''),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          if (quality.badgeText != null)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.brandOrange.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.brandOrangeLight,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        quality.badgeText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamGrid extends StatelessWidget {
  const _TeamGrid({required this.team, required this.isCompact});

  final List<TeamMember> team;
  final bool isCompact;

  Widget _avatarFallback() {
    return Container(
      color: const Color(0xFFE3E6E8),
      alignment: Alignment.bottomCenter,
      child: const Icon(
        Icons.person_rounded,
        size: 96,
        color: Color(0xFFAEB4B9),
      ),
    );
  }

  Widget _buildCard(TeamMember member) {
    final rawUrl = member.imageUrl.trim();
    // Show clean avatar placeholder until real portraits are uploaded to Supabase Storage
    final isRealUploadedPhoto = rawUrl.startsWith(
      'https://tzwakrqshmqnwybwxcnb.supabase.co/storage/',
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEBE7E0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1.08,
            child: isRealUploadedPhoto
                ? Image.network(
                    rawUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/team_placeholder.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _avatarFallback(),
                    ),
                  )
                : Image.asset(
                    'assets/images/team_placeholder.png',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _avatarFallback(),
                  ),
          ),
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    member.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: AppColors.textDark,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    member.role,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFA86A35),
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (team.isEmpty) return const SizedBox.shrink();

    if (isCompact) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: team
                .map((m) => SizedBox(width: cardWidth, child: _buildCard(m)))
                .toList(),
          );
        },
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < team.length; i++) ...[
          Expanded(child: _buildCard(team[i])),
          if (i != team.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}


