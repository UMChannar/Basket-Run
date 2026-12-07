import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_text_field.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_bloc.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_event.dart';
import 'package:basket_run/features/shopping/presentation/bloc/barcode_scanner_state.dart';
import 'package:basket_run/features/shopping/presentation/widgets/stock_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BarcodeScannerPage extends StatelessWidget {
  const BarcodeScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BarcodeScannerBloc>(
      create: (_) => sl<BarcodeScannerBloc>(),
      child: const _BarcodeScannerView(),
    );
  }
}

class _BarcodeScannerView extends StatefulWidget {
  const _BarcodeScannerView();

  @override
  State<_BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<_BarcodeScannerView> {
  final _barcodeCtrl = TextEditingController();

  static const _demoBarcodes = [
    ('🥛 Whole Milk', '049000028904'),
    ('🥑 Avocados', '049000010011'),
    ('🥖 Sourdough', '049000040032'),
    ('🥚 Brown Eggs', '049000050049'),
  ];

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    super.dispose();
  }

  void _lookup(String code) {
    _barcodeCtrl.text = code;
    context.read<BarcodeScannerBloc>().add(BarcodeDetected(code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.barcodeTitle),
        actions: [
          BlocSelector<BarcodeScannerBloc, BarcodeScannerState, bool>(
            selector: (s) => s.torchEnabled,
            builder: (context, torchOn) => IconButton(
              onPressed: () => context.read<BarcodeScannerBloc>().add(
                const BarcodeTorchToggled(),
              ),
              tooltip: 'Toggle torch',
              icon: Icon(
                torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Simulated Camera Viewfinder
              Container(
                height: 210,
                decoration: BoxDecoration(
                  color: const Color(0xFF0C130F),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 220,
                      height: 112,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: colors.primary, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 44,
                            color: colors.primary,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            width: 180,
                            height: 2,
                            color: colors.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Text(
                        l10n.barcodeHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Quick Demo Barcodes for one-device testing
              Text(
                l10n.barcodeDemoSamples,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final (label, code) in _demoBarcodes)
                    ActionChip(
                      label: Text(label),
                      onPressed: () => _lookup(code),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _barcodeCtrl,
                      label: l10n.barcodeManualLabel,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton(
                    onPressed: () => _lookup(_barcodeCtrl.text),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(88, 52),
                    ),
                    child: Text(l10n.barcodeLookupCta),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Result Card
              BlocBuilder<BarcodeScannerBloc, BarcodeScannerState>(
                builder: (context, state) {
                  if (state.status == BarcodeScannerStatus.loading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (state.status == BarcodeScannerStatus.notFound) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          state.failure?.message ?? l10n.errorGeneric,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    );
                  }
                  if (state.status == BarcodeScannerStatus.matched &&
                      state.matchedProduct != null) {
                    final product = state.matchedProduct!;
                    final variant = product.defaultVariant;
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        side: BorderSide(color: colors.primary, width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '✓ ${l10n.barcodeMatchFound}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                StockBadge(stockQty: product.stockQty),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    product.icon,
                                    style: const TextStyle(fontSize: 30),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      Text(
                                        '${variant.label} · '
                                        '${CurrencyFormatter.formatCents(variant.priceCents)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    label: l10n.barcodeScanAnother,
                                    variant: AppButtonVariant.outlined,
                                    onPressed: () {
                                      _barcodeCtrl.clear();
                                      context.read<BarcodeScannerBloc>().add(
                                        const BarcodeScanReset(),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: AppButton(
                                    label: l10n.barcodeViewDetails,
                                    onPressed: () => context.push(
                                      AppRoutes.productDetailPath(product.id),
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
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
