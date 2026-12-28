import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_components.dart';

class ManufacturingPage extends StatelessWidget {
  const ManufacturingPage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  final SiteBundle bundle;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final hero = bundle.heroFor('manufacturing');
    final topBadges = bundle.badgesFor('manufacturing_strip');
    final stages = bundle.manufacturingStages;
    final highlights = bundle.manufacturingHighlights;
    final stats = bundle.statsFor('manufacturing');
    final tech = bundle.aboutSections['tech_craftsmanship'];
    final bottomCta = bundle.aboutSections['manufacturing_cta'];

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
                    width: 270,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.48),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          children: [
                            SizedBox(
                              width: 22,
                              child: Divider(color: AppColors.brandOrange),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'SINCE 2010',
                              style: TextStyle(
                                color: AppColors.brandOrangeLight,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final h in hero.highlights)
                          if (h.subtitle == 'badge') ...[
                            const Divider(
                                height: 22, color: AppColors.darkBorder),
                            Row(
                              children: [
                                Icon(
                                  AppIconMapper.resolve(h.icon),
                                  color: AppColors.brandGreen,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    h.title,
                                    style: const TextStyle(
                                      color: AppColors.textLightMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.brandGreen,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      h.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  )
                : null,
          ),

        // 2. Top 4-Column Highlights Strip
        if (topBadges.isNotEmpty)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: CenteredContainer(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: 24,
                runSpacing: 16,
                children: topBadges.map((b) {
                      final color = AppIconMapper.resolveColor(b.accentColor);
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(AppIconMapper.resolve(b.iconName),
                              color: color, size: 26),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppColors.textDark,
                                ),
                              ),
                              if (b.subtitle != null)
                                Text(
                                  b.subtitle!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

            // 3. 7-Step Manufacturing Process
            CenteredContainer(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 46,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 40, height: 1, color: AppColors.cardBorder),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'INSIDE OUR FACTORY',
                          style: TextStyle(
                            color: AppColors.brandOrange,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Container(width: 40, height: 1, color: AppColors.cardBorder),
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
                        TextSpan(text: 'Our Manufacturing '),
                        TextSpan(
                          text: 'Process',
                          style: TextStyle(color: AppColors.brandGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: const Text(
                      'Seven carefully controlled stages transform raw timber into strong, durable and beautiful plywood — built to perform and built to last.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textBody,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 7 Cards Row on Wide Desktop / Responsive Grid on Tablet & Mobile
                  if (width >= 1180)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < stages.length; i++) ...[
                            Expanded(child: _StageCard(stage: stages[i])),
                            if (i != stages.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3),
                                child: Center(
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: AppColors.brandOrange,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      alignment: WrapAlignment.center,
                      children: stages
                          .map(
                            (s) => SizedBox(
                              width: width < 600 ? double.infinity : 250,
                              child: _StageCard(stage: s),
                            ),
                          )
                          .toList(),
                    ),

                  const SizedBox(height: 36),

                  // 4. Technology Meets Craftsmanship Split Dark Card
                  if (tech != null)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x28000000),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: isCompact
                          ? Column(
                              children: [
                                _TechImagePane(tech: tech),
                                _TechDetailsPane(
                                  tech: tech,
                                  highlights: highlights,
                                  stats: stats,
                                ),
                              ],
                            )
                          : IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 48,
                                    child: _TechImagePane(tech: tech),
                                  ),
                                  Expanded(
                                    flex: 52,
                                    child: _TechDetailsPane(
                                      tech: tech,
                                      highlights: highlights,
                                      stats: stats,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                ],
              ),
            ),

            // 5. Bottom Wood Banner
            if (bottomCta != null)
              Container(
                width: double.infinity,
                color: AppColors.darkBg,
                child: Stack(
                  children: [
                    if (bottomCta.imageUrl != null)
                      Positioned.fill(
                        child: NetworkPhoto(url: bottomCta.imageUrl!),
                      ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.85),
                              Colors.black.withValues(alpha: 0.55),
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
                        runSpacing: 16,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${bottomCta.title}\n${bottomCta.titleHighlight ?? ''}',
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 14),
                              OrangeGradientButton(
                                label: bottomCta.ctaLabel ?? 'Explore Our Range',
                                trailingIcon: Icons.arrow_forward_rounded,
                                borderRadius: 8,
                                onPressed: () => onNavigate(
                                  bottomCta.ctaRoute ?? '/products',
                                ),
                              ),
                            ],
                          ),
                          if (bottomCta.eyebrow != null)
                            Text(
                              bottomCta.eyebrow!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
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
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage});

  final ManufacturingStage stage;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              NetworkPhoto(
                url: stage.imageUrl,
                height: 112,
                width: double.infinity,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(11)),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    gradient: AppColors.orangeGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${stage.stepNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  stage.description,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textBody,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      AppIconMapper.resolve(stage.highlightIcon),
                      size: 13,
                      color: AppColors.brandGreen,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        stage.highlightLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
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
}

class _TechImagePane extends StatelessWidget {
  const _TechImagePane({required this.tech});

  final AboutSection tech;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 280),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(url: tech.imageUrl ?? ''),
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.orangeGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                tech.eyebrow ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechDetailsPane extends StatelessWidget {
  const _TechDetailsPane({
    required this.tech,
    required this.highlights,
    required this.stats,
  });

  final AboutSection tech;
  final List<ManufacturingHighlight> highlights;
  final List<CompanyStat> stats;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              children: [
                TextSpan(text: '${tech.title} '),
                if (tech.titleHighlight != null)
                  TextSpan(
                    text: tech.titleHighlight,
                    style: const TextStyle(color: AppColors.brandGreen),
                  ),
              ],
            ),
          ),
          if (tech.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              tech.subtitle!,
              style: const TextStyle(
                color: AppColors.textLightMuted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 20,
            runSpacing: 16,
            children: highlights.map((h) {
              return SizedBox(
                width: 230,
                child: Row(
                  children: [
                    Icon(
                      AppIconMapper.resolve(h.iconName),
                      color: AppIconMapper.resolveColor(h.accentColor),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            h.subtitle,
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
              );
            }).toList(),
          ),
          const Divider(height: 30, color: AppColors.darkBorder),
          Wrap(
            spacing: 28,
            runSpacing: 12,
            children: stats.map((s) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.valueText,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppIconMapper.resolveColor(s.accentColor),
                    ),
                  ),
                  Text(
                    s.label,
                    style: const TextStyle(
                      color: AppColors.textLightMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}


