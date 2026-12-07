import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_event.dart';
import 'package:basket_run/features/shopping/domain/services/stock_policy.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_detail_cubit.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_detail_state.dart';
import 'package:basket_run/features/shopping/presentation/widgets/stock_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailCubit>(
      create: (_) => sl<ProductDetailCubit>()..load(productId),
      child: _ProductDetailView(productId: productId),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.productDetailsTitle)),
      body: SafeArea(
        child: BlocBuilder<ProductDetailCubit, ProductDetailState>(
          builder: (context, state) {
            if (state.status == ProductDetailStatus.initial ||
                state.status == ProductDetailStatus.loading) {
              return const LoadingView(itemCount: 3);
            }
            if (state.status == ProductDetailStatus.failure ||
                state.product == null) {
              return ErrorView(
                message: state.failure?.message ?? l10n.errorGeneric,
                onRetry: () =>
                    context.read<ProductDetailCubit>().load(productId),
              );
            }

            final product = state.product!;
            final isOos =
                StockPolicy.statusFor(product.stockQty) ==
                StockStatus.outOfStock;
            final subOptions = [
              ('similar_brand', l10n.productSubSimilar),
              ('refund', l10n.productSubRefund),
              ('call_me', l10n.productSubCall),
            ];

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          height: 196,
                          color: colors.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: Hero(
                            tag: 'product_icon_${product.id}',
                            child: Text(
                              product.icon,
                              style: const TextStyle(fontSize: 88),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  StockBadge(stockQty: product.stockQty),
                                  Text(
                                    '⭐ ${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                product.name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                product.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                l10n.productSelectUnit,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final variant in product.variants)
                                    ChoiceChip(
                                      selected:
                                          state.selectedVariant?.id ==
                                          variant.id,
                                      onSelected: (_) => context
                                          .read<ProductDetailCubit>()
                                          .selectVariant(variant),
                                      label: Text(
                                        '${variant.label} · '
                                        '${CurrencyFormatter.formatCents(variant.priceCents)}',
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                l10n.productIfOutOfStock,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final (key, label) in subOptions)
                                    ChoiceChip(
                                      selected: state.substitutionPref == key,
                                      onSelected: (_) => context
                                          .read<ProductDetailCubit>()
                                          .selectSubstitutionPref(key),
                                      label: Text(label),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Sticky Add to Basket bar
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.outline)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.outline),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: isOos
                                  ? null
                                  : () => context
                                        .read<ProductDetailCubit>()
                                        .decrementQuantity(),
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Text(
                              '${state.quantity}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              onPressed: isOos
                                  ? null
                                  : () => context
                                        .read<ProductDetailCubit>()
                                        .incrementQuantity(),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: isOos
                              ? l10n.stockOutOfStock
                              : l10n.productAddToBasket(
                                  CurrencyFormatter.formatCents(
                                    state.lineTotalCents,
                                  ),
                                ),
                          onPressed: isOos || state.selectedVariant == null
                              ? null
                              : () {
                                  context.read<CartBloc>().add(
                                    CartItemAdded(
                                      productId: product.id,
                                      variantId: state.selectedVariant!.id,
                                      quantity: state.quantity,
                                      substitutionPref: state.substitutionPref,
                                    ),
                                  );
                                  AppSnackBar.showSuccess(
                                    context,
                                    l10n.productAddedSnack(product.name),
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
