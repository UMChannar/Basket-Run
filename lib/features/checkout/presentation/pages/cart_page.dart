import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/empty_view.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/checkout/domain/entities/cart_item.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_event.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cartTitle)),
      body: SafeArea(
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            return switch (state.status) {
              CartStatus.initial || CartStatus.loading => const LoadingView(),
              CartStatus.failure => ErrorView(
                message: state.failure?.message ?? l10n.errorGeneric,
                onRetry: () => context.read<CartBloc>().add(
                  const CartSubscriptionRequested(),
                ),
              ),
              CartStatus.empty => EmptyView(
                emoji: '🧺',
                title: l10n.cartEmptyTitle,
                subtitle: l10n.cartEmptySubtitle,
                actionLabel: l10n.cartStartShopping,
                onAction: () => context.go(AppRoutes.shop),
              ),
              CartStatus.success => Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        _FreeDeliveryBanner(state: state),
                        const SizedBox(height: AppSpacing.md),
                        for (final item in state.items) ...[
                          _CartItemCard(item: item),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border(top: BorderSide(color: colors.outline)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.cartSubtotal,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatCents(
                                state.summary.subtotalCents,
                              ),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: l10n.cartChooseSlotCta,
                          icon: Icons.schedule_rounded,
                          onPressed: state.summary.meetsMinOrder
                              ? () => context.push(AppRoutes.slotPicker)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  const _FreeDeliveryBanner({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final summary = state.summary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    summary.qualifiesFreeDelivery
                        ? '🎉 ${l10n.cartFreeDeliveryUnlocked}'
                        : l10n.cartAddForFreeDelivery(
                            CurrencyFormatter.formatCents(
                              summary.amountToFreeDeliveryCents,
                            ),
                          ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${(summary.freeDeliveryProgress * 100).round()}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: summary.freeDeliveryProgress,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              summary.meetsMinOrder
                  ? l10n.cartMinOrderMet
                  : l10n.cartMinOrderRemaining(
                      CurrencyFormatter.formatCents(
                        summary.amountToMinOrderCents,
                      ),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: summary.meetsMinOrder
                    ? colors.primary
                    : colors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item});

  final CartItem item;

  String _subLabel(BuildContext context, String key) {
    final l10n = context.l10n;
    return switch (key) {
      'refund' => l10n.productSubRefund,
      'call_me' => l10n.productSubCall,
      _ => l10n.productSubSimilar,
    };
  }

  void _cycleSubstitution(BuildContext context) {
    const order = ['similar_brand', 'refund', 'call_me'];
    final next =
        order[(order.indexOf(item.substitutionPref) + 1) % order.length];
    context.read<CartBloc>().add(
      CartItemSubstitutionChanged(cartItemId: item.id, substitutionPref: next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  alignment: Alignment.center,
                  child: Text(item.icon, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${item.variantLabel} · '
                        '${CurrencyFormatter.formatCents(item.unitPriceCents)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outline),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => context.read<CartBloc>().add(
                          CartItemQuantityChanged(
                            cartItemId: item.id,
                            quantity: item.quantity - 1,
                          ),
                        ),
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Text(
                        '${item.quantity}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => context.read<CartBloc>().add(
                          CartItemQuantityChanged(
                            cartItemId: item.id,
                            quantity: item.quantity + 1,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => _cycleSubstitution(context),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      '🔁 ${_subLabel(context, item.substitutionPref)} ▾',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Text(
                  CurrencyFormatter.formatCents(item.lineTotalCents),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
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
