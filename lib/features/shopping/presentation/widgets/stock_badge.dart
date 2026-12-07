import 'package:basket_run/core/theme/app_colors.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/features/shopping/domain/services/stock_policy.dart';
import 'package:flutter/material.dart';

class StockBadge extends StatelessWidget {
  const StockBadge({required this.stockQty, super.key});

  final int stockQty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = StockPolicy.statusFor(stockQty);

    final (label, bg, fg) = switch (status) {
      StockStatus.inStock => (
        l10n.stockInStock,
        colors.primaryContainer,
        colors.primary,
      ),
      StockStatus.lowStock => (
        l10n.stockLowStock(stockQty),
        isDark
            ? AppColors.darkWarning.withValues(alpha: 0.16)
            : AppColors.lightWarningSoft,
        isDark ? AppColors.darkWarning : AppColors.lightWarning,
      ),
      StockStatus.outOfStock => (
        l10n.stockOutOfStock,
        isDark
            ? AppColors.darkError.withValues(alpha: 0.16)
            : AppColors.lightErrorSoft,
        colors.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}
