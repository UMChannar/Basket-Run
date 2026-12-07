import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Skeleton loading placeholder used across async screens.
class LoadingView extends StatelessWidget {
  const LoadingView({this.itemCount = 4, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, index) => Container(
        height: index == 0 ? 112 : 84,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }
}
