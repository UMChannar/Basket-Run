import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SupportHubPage extends StatelessWidget {
  const SupportHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final topics = [
      (
        '🗓️',
        l10n.supportTopicSlot,
        l10n.supportTopicSlotSub,
        'Change delivery slot',
      ),
      (
        '📦',
        l10n.supportTopicMissing,
        l10n.supportTopicMissingSub,
        'Report missing item',
      ),
      (
        '🔁',
        l10n.supportTopicSubs,
        l10n.supportTopicSubsSub,
        'Substitution help',
      ),
      (
        '💬',
        l10n.supportTopicHuman,
        l10n.supportTopicHumanSub,
        'Speak to human',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supportHubTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Basket Buddy Hero Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary,
                    colors.primary.withValues(alpha: 0.82),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colors.onPrimary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        alignment: Alignment.center,
                        child: const Text('🤖', style: TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.supportBotName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.supportBotTagline,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onPrimary.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.supportStartChat,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => context.push(AppRoutes.supportChat),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.supportQuickTopics,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.25,
              children: [
                for (final (icon, title, sub, prompt) in topics)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push(
                        '${AppRoutes.supportChat}?topic=${Uri.encodeQueryComponent(prompt)}',
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(icon, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
