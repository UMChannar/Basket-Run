import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/features/checkout/domain/services/cart_pricing_calculator.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_state.dart';
import 'package:basket_run/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({
    required this.slotDate,
    required this.slotWindow,
    required this.slotFeeCents,
    super.key,
  });

  final String slotDate;
  final String slotWindow;
  final int slotFeeCents;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckoutBloc>(
      create: (_) => sl<CheckoutBloc>(),
      child: _CheckoutView(
        slotDate: slotDate,
        slotWindow: slotWindow,
        slotFeeCents: slotFeeCents,
      ),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView({
    required this.slotDate,
    required this.slotWindow,
    required this.slotFeeCents,
  });

  final String slotDate;
  final String slotWindow;
  final int slotFeeCents;

  static const _paymentMethods = [
    ('💳', 'Visa •••• 4242', 'Expires 08/28'),
    ('', 'Apple Pay', 'Instant checkout'),
    ('💵', 'Cash on Delivery', 'Pay at doorstep'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocListener<CheckoutBloc, CheckoutState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == CheckoutStatus.success) {
          AppSnackBar.showSuccess(context, l10n.checkoutOrderPlacedSnack);
          context.go(AppRoutes.orders);
        } else if (state.status == CheckoutStatus.failure &&
            state.failure != null) {
          AppSnackBar.showError(context, state.failure!.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.checkoutTitle),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Text(
                  l10n.checkoutStep,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final summary = CartPricingCalculator.calculate(
                items: cartState.items,
                selectedSlotFeeCents: slotFeeCents,
              );

              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        // Address & Delivery Slot Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      '📍',
                                      style: TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Home · 742 Evergreen Terrace, Apt 4B',
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            'Leave at front porch',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          context.push(AppRoutes.addresses),
                                      child: Text(l10n.actionEdit),
                                    ),
                                  ],
                                ),
                                const Divider(height: AppSpacing.md),
                                Row(
                                  children: [
                                    const Text(
                                      '🗓️',
                                      style: TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        '$slotDate · $slotWindow',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => context.pop(),
                                      child: Text(l10n.actionEdit),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Payment Method (Mock)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: BlocBuilder<CheckoutBloc, CheckoutState>(
                              builder: (context, checkoutState) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          l10n.checkoutPaymentTitle,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.xs,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                colors.surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.checkoutMockBadge,
                                            style: theme.textTheme.labelSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    for (final (icon, label, sub)
                                        in _paymentMethods) ...[
                                      _PaymentTile(
                                        icon: icon,
                                        label: label,
                                        subtitle: sub,
                                        selected:
                                            checkoutState.paymentMethod ==
                                            label,
                                        onTap: () =>
                                            context.read<CheckoutBloc>().add(
                                              CheckoutPaymentSelected(label),
                                            ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Order Summary
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.checkoutSummaryTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                _SummaryRow(
                                  label: l10n.checkoutItemsSubtotal(
                                    summary.itemCount,
                                  ),
                                  value: CurrencyFormatter.formatCents(
                                    summary.subtotalCents,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                _SummaryRow(
                                  label: l10n.checkoutDeliveryFee,
                                  value: summary.deliveryFeeCents == 0
                                      ? l10n.slotFeeFree
                                      : CurrencyFormatter.formatCents(
                                          summary.deliveryFeeCents,
                                        ),
                                  highlight: summary.deliveryFeeCents == 0,
                                ),
                                const Divider(height: AppSpacing.md),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.checkoutTotal,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      CurrencyFormatter.formatCents(
                                        summary.totalCents,
                                      ),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border(top: BorderSide(color: colors.outline)),
                    ),
                    child: BlocSelector<CheckoutBloc, CheckoutState, bool>(
                      selector: (s) => s.status == CheckoutStatus.submitting,
                      builder: (context, isSubmitting) => AppButton(
                        label: l10n.checkoutPlaceOrder(
                          CurrencyFormatter.formatCents(summary.totalCents),
                        ),
                        isLoading: isSubmitting,
                        onPressed: summary.meetsMinOrder
                            ? () => context.read<CheckoutBloc>().add(
                                CheckoutOrderSubmitted(
                                  addressSnapshot:
                                      'Home · 742 Evergreen Terrace, Apt 4B',
                                  slotDate: slotDate,
                                  slotWindow: slotWindow,
                                  deliveryFeeCents: summary.deliveryFeeCents,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? colors.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: selected ? colors.primary : colors.outline),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? colors.primary : colors.outline,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: highlight ? colors.primary : null,
          ),
        ),
      ],
    );
  }
}
