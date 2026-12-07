import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/empty_view.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/product_search_state.dart';
import 'package:basket_run/features/shopping/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProductSearchPage extends StatelessWidget {
  const ProductSearchPage({this.initialCategoryId, super.key});

  final String? initialCategoryId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductSearchBloc>(
      create: (_) =>
          sl<ProductSearchBloc>()
            ..add(SearchInitialized(categoryId: initialCategoryId)),
      child: const _ProductSearchView(),
    );
  }
}

class _ProductSearchView extends StatefulWidget {
  const _ProductSearchView();

  @override
  State<_ProductSearchView> createState() => _ProductSearchViewState();
}

class _ProductSearchViewState extends State<_ProductSearchView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          onChanged: (q) =>
              context.read<ProductSearchBloc>().add(SearchQueryChanged(q)),
          decoration: InputDecoration(
            hintText: l10n.shopSearchHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.barcode),
            tooltip: l10n.barcodeTitle,
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            BlocBuilder<ProductSearchBloc, ProductSearchState>(
              buildWhen: (prev, curr) =>
                  prev.inStockOnly != curr.inStockOnly ||
                  prev.organicOnly != curr.organicOnly ||
                  prev.underFiveOnly != curr.underFiveOnly,
              builder: (context, state) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(l10n.searchFilterInStock),
                        selected: state.inStockOnly,
                        onSelected: (_) => context
                            .read<ProductSearchBloc>()
                            .add(const SearchInStockToggled()),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: Text(l10n.searchFilterOrganic),
                        selected: state.organicOnly,
                        onSelected: (_) => context
                            .read<ProductSearchBloc>()
                            .add(const SearchOrganicToggled()),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: Text(l10n.searchFilterUnderFive),
                        selected: state.underFiveOnly,
                        onSelected: (_) => context
                            .read<ProductSearchBloc>()
                            .add(const SearchUnderFiveToggled()),
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            Expanded(
              child: BlocBuilder<ProductSearchBloc, ProductSearchState>(
                builder: (context, state) {
                  return switch (state.status) {
                    ProductSearchStatus.initial ||
                    ProductSearchStatus.loading => const LoadingView(),
                    ProductSearchStatus.failure => ErrorView(
                      message: state.failure?.message ?? l10n.errorGeneric,
                      onRetry: () => context.read<ProductSearchBloc>().add(
                        SearchQueryChanged(_searchCtrl.text),
                      ),
                    ),
                    ProductSearchStatus.empty => EmptyView(
                      emoji: '🔍',
                      title: l10n.searchEmptyTitle,
                      subtitle: l10n.searchEmptySubtitle,
                    ),
                    ProductSearchStatus.success => GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: state.products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppSpacing.sm,
                            crossAxisSpacing: AppSpacing.sm,
                            childAspectRatio: 0.74,
                          ),
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return ProductCard(
                          product: product,
                          onTap: () => context.push(
                            AppRoutes.productDetailPath(product.id),
                          ),
                        );
                      },
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
