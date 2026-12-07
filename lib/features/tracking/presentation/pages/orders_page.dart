import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/core/widgets/empty_view.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/tracking/domain/entities/order.dart';
import 'package:basket_run/features/tracking/presentation/bloc/orders_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersBloc>(
      create: (_) => sl<OrdersBloc>()..add(const OrdersStarted()),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocListener<OrdersBloc, OrdersState>(
      listenWhen: (prev, curr) =>
          curr.reorderedItemCount != null &&
          prev.reorderedItemCount != curr.reorderedItemCount,
      listener: (context, state) {
        AppSnackBar.showSuccess(
          context,
          l10n.listsAddedToBasketSnack(state.reorderedItemCount!),
          actionLabel: l10n.navBasket,
          onAction: () => context.go(AppRoutes.basket),
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.ordersTitle)),
        body: SafeArea(
          child: BlocBuilder<OrdersBloc, OrdersState>(
            builder: (context, state) {
              return switch (state.status) {
                OrdersStatus.initial ||
                OrdersStatus.loading => const LoadingView(),
                OrdersStatus.failure => ErrorView(
                  message: state.failure?.message ?? l10n.errorGeneric,
                  onRetry: () =>
                      context.read<OrdersBloc>().add(const OrdersStarted()),
                ),
                OrdersStatus.empty => EmptyView(
                  emoji: '📦',
                  title: l10n.ordersEmptyTitle,
                  subtitle: l10n.ordersEmptySubtitle,
                  actionLabel: l10n.cartStartShopping,
                  onAction: () => context.go(AppRoutes.shop),
                ),
                OrdersStatus.success => ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    if (state.activeOrders.isNotEmpty) ...[
                      for (final order in state.activeOrders) ...[
                        _ActiveOrderCard(order: order),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                    if (state.pastOrders.isNotEmpty) ...[
                      Text(
                        l10n.ordersHistoryHeader,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final order in state.pastOrders) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '#${order.orderNumber} · ${l10n.orderStepDelivered}',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${order.slotDate} · ${order.totalItemCount} items · '
                                        '${CurrencyFormatter.formatCents(order.totalCents)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                FilledButton.tonal(
                                  onPressed: () => context
                                      .read<OrdersBloc>()
                                      .add(OrderReorderRequested(order.id)),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                  ),
                                  child: Text(l10n.ordersReorderCta),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ],
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.order});

  final GroceryOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final steps = [
      (OrderStatus.placed, l10n.orderStepPlaced),
      (OrderStatus.confirmed, l10n.orderStepConfirmed),
      (OrderStatus.packing, l10n.orderStepPacking),
      (OrderStatus.outForDelivery, l10n.orderStepOutForDelivery),
      (OrderStatus.delivered, l10n.orderStepDelivered),
    ];
    final currentIdx = order.status.index;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      steps[currentIdx].$2,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Order #${order.orderNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    '${order.slotDate} · ${order.slotWindow}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // 5-Step Vertical Timeline
            for (var i = 0; i < steps.length; i++) ...[
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= currentIdx
                          ? colors.primary
                          : colors.surfaceContainerHighest,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      i < currentIdx
                          ? '✓'
                          : (i == currentIdx ? '●' : '${i + 1}'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: i <= currentIdx
                            ? colors.onPrimary
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      steps[i].$2,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: i <= currentIdx
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: i <= currentIdx
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              if (i < steps.length - 1) const SizedBox(height: AppSpacing.xs),
            ],
            if (order.shopperNote != null && order.shopperNote!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  '🔁 ${order.shopperNote!}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (order.status.next != null)
                  Expanded(
                    child: AppButton(
                      label: l10n.ordersSimulateNextStep,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => context.read<OrdersBloc>().add(
                        OrderStatusAdvanceRequested(order.id),
                      ),
                    ),
                  ),
                if (order.status.next != null)
                  const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton(
                    label: l10n.ordersAskSupportBot,
                    variant: AppButtonVariant.tonal,
                    icon: Icons.smart_toy_outlined,
                    onPressed: () => context.push(AppRoutes.supportChat),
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
