import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';
import '../../core/models/app_models.dart';
import '../../core/widgets/section_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.moduleOverview,
    required this.focusCount,
    required this.todayItems,
    required this.onOpenModule,
  });

  final List<ModuleOverview> moduleOverview;
  final int focusCount;
  final List<String> todayItems;
  final ValueChanged<int> onOpenModule;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isWide = MediaQuery.sizeOf(context).width >= 1200;
    final effectiveTodayItems = todayItems.isEmpty
        ? [
            strings.isChinese
                ? '\u6682\u65f6\u6ca1\u6709\u5f85\u529e\u91cd\u70b9\uff0c\u53ef\u4ee5\u5728\u4efb\u4e00\u6a21\u5757\u91cc\u65b0\u5efa\u5185\u5bb9\u3002'
                : 'No urgent focus items right now. Create something in any module to get started.',
          ]
        : todayItems;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF5EA975),
            border: Border.all(color: const Color(0xFF221B3A), width: 4),
            boxShadow: const [
              BoxShadow(color: Color(0xFF221B3A), offset: Offset(10, 10)),
            ],
            gradient: const LinearGradient(
              colors: [Color(0xFF5EA975), Color(0xFF8ED9A8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.dashboardHeadline,
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.dashboardSubtitle,
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4F1CC),
                        border: Border.all(
                          color: const Color(0xFF221B3A),
                          width: 3,
                        ),
                      ),
                      child: Text(
                        strings.dashboardFocusTag,
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF221B3A),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _HeroPickup(
                          label: 'FOCUS +12',
                          color: Color(0xFFD4F1CC),
                        ),
                        _HeroPickup(label: 'SAVE', color: Color(0xFF8ED9A8)),
                        _HeroPickup(
                          label: 'SYNC OFF',
                          color: Color(0xFFE3F6E8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _HeroMetric(
                title: strings.dashboardHeroTitle,
                value: '$focusCount',
                caption: strings.dashboardHeroCaption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: strings.dashboardModulesTitle,
          trailing: Text(
            strings.dashboardOfflineFirst,
            style: textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: moduleOverview
                .asMap()
                .entries
                .map(
                  (entry) => _ModuleOverviewCard(
                    module: entry.value,
                    wide: isWide,
                    onTap: () => onOpenModule(entry.key + 1),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 900;
            final summaryCard = _SimpleListCard(
              title: strings.dashboardTodayTitle,
              items: effectiveTodayItems,
            );
            final nextStepCard = _SimpleListCard(
              title: strings.dashboardNextStepsTitle,
              items: strings.dashboardNextStepItems,
            );

            if (!twoColumns) {
              return Column(
                children: [
                  summaryCard,
                  const SizedBox(height: 16),
                  nextStepCard,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: summaryCard),
                const SizedBox(width: 16),
                Expanded(child: nextStepCard),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.title,
    required this.value,
    required this.caption,
  });

  final String title;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F6E8),
        border: Border.all(color: const Color(0xFF221B3A), width: 4),
        boxShadow: const [
          BoxShadow(color: Color(0xFF221B3A), offset: Offset(6, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF221B3A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            key: const Key('dashboard_focus_count'),
            style: const TextStyle(
              color: Color(0xFF221B3A),
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            style: const TextStyle(
              color: Color(0xFF221B3A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleOverviewCard extends StatelessWidget {
  const _ModuleOverviewCard({
    required this.module,
    required this.wide,
    required this.onTap,
  });

  final ModuleOverview module;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = wide ? 320.0 : 280.0;
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('dashboard_card_${module.id}'),
        onTap: onTap,
        child: Ink(
          width: width,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _cardColorFor(module.id),
            border: Border.all(color: const Color(0xFF221B3A), width: 4),
            boxShadow: const [
              BoxShadow(color: Color(0xFF221B3A), offset: Offset(6, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  border: Border.all(color: const Color(0xFF221B3A), width: 3),
                ),
                child: Icon(module.icon),
              ),
              const SizedBox(height: 16),
              Text(
                module.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(module.tagline),
              const SizedBox(height: 16),
              Text(
                module.metric,
                key: Key('dashboard_metric_${module.id}'),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                module.status,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF5F636C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _cardColorFor(String id) => switch (id) {
    'knowledge' => const Color(0xFFE3F6E8),
    'calendar' => const Color(0xFFD4F1CC),
    'travel' => const Color(0xFFB9E3C6),
    _ => const Color(0xFFF4FBEF),
  };
}

class _HeroPickup extends StatelessWidget {
  const _HeroPickup({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFF221B3A), width: 3),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF221B3A),
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SimpleListCard extends StatelessWidget {
  const _SimpleListCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: Column(
        children: items
            .map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(item),
              ),
            )
            .toList(),
      ),
    );
  }
}
