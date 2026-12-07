import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/core/widgets/empty_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';
import 'package:basket_run/features/lists/presentation/bloc/shopping_lists_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ListDetailPage extends StatelessWidget {
  const ListDetailPage({required this.listId, super.key});

  final String listId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ShoppingListsBloc>(
      create: (_) => sl<ShoppingListsBloc>()..add(const ShoppingListsStarted()),
      child: _ListDetailView(listId: listId),
    );
  }
}

class _ListDetailView extends StatelessWidget {
  const _ListDetailView({required this.listId});

  final String listId;

  String _subLabel(BuildContext context, String key) {
    final l10n = context.l10n;
    return switch (key) {
      'refund' => l10n.productSubRefund,
      'call_me' => l10n.productSubCall,
      _ => l10n.productSubSimilar,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<ShoppingListsBloc, ShoppingListsState>(
      listenWhen: (prev, curr) =>
          curr.lastAddedCount != null &&
          prev.lastAddedCount != curr.lastAddedCount,
      listener: (context, state) {
        AppSnackBar.showSuccess(
          context,
          l10n.listsAddedToBasketSnack(state.lastAddedCount!),
        );
        context.go(AppRoutes.basket);
      },
      builder: (context, state) {
        if (state.status == ShoppingListsStatus.initial ||
            state.status == ShoppingListsStatus.loading) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.listsTitle)),
            body: const LoadingView(),
          );
        }

        ShoppingList? list;
        for (final l in state.lists) {
          if (l.id == listId) {
            list = l;
            break;
          }
        }

        if (list == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.listsTitle)),
            body: EmptyView(
              title: l10n.listsEmptyTitle,
              subtitle: l10n.listsEmptySubtitle,
            ),
          );
        }

        final currentList = list;
        return Scaffold(
          appBar: AppBar(title: Text(currentList.name)),
          body: SafeArea(
            child: currentList.items.isEmpty
                ? EmptyView(
                    emoji: currentList.icon,
                    title: l10n.emptyDefaultTitle,
                    subtitle: l10n.emptyDefaultSubtitle,
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                              child: Text(
                                '🔁 ${l10n.listsSubHint}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            for (final item in currentList.items) ...[
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            item.icon,
                                            style: const TextStyle(
                                              fontSize: 28,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.productName,
                                                  style: theme
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                Text(
                                                  '${item.variantLabel} · ×${item.quantity} · '
                                                  '${CurrencyFormatter.formatCents(item.lineTotalCents)}',
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: colors
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: AppSpacing.md),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            l10n.productIfOutOfStock,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                          ),
                                          ActionChip(
                                            label: Text(
                                              '${_subLabel(context, item.substitutionPref)} ▾',
                                            ),
                                            onPressed: () {
                                              const order = [
                                                'similar_brand',
                                                'refund',
                                                'call_me',
                                              ];
                                              final next =
                                                  order[(order.indexOf(
                                                            item.substitutionPref,
                                                          ) +
                                                          1) %
                                                      order.length];
                                              context
                                                  .read<ShoppingListsBloc>()
                                                  .add(
                                                    ListItemSubstitutionUpdated(
                                                      itemId: item.id,
                                                      substitutionPref: next,
                                                    ),
                                                  );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            top: BorderSide(color: colors.outline),
                          ),
                        ),
                        child: AppButton(
                          label: l10n.listsAddAllWithPrice(
                            CurrencyFormatter.formatCents(
                              currentList.totalCents,
                            ),
                          ),
                          onPressed: () => context
                              .read<ShoppingListsBloc>()
                              .add(ShoppingListAddedToCart(currentList.id)),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
