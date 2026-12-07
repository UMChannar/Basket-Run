import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/currency_formatter.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/features/checkout/domain/entities/delivery_slot.dart';
import 'package:basket_run/features/checkout/presentation/bloc/slot_picker_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SlotPickerPage extends StatelessWidget {
  const SlotPickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SlotPickerCubit>(
      create: (_) => sl<SlotPickerCubit>(),
      child: const _SlotPickerView(),
    );
  }
}

class _SlotPickerView extends StatelessWidget {
  const _SlotPickerView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.slotPickerTitle),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Text(
                l10n.slotPickerStep,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<SlotPickerCubit, SlotPickerState>(
          builder: (context, state) {
            return Column(
              children: [
                // Horizontal 5-day strip
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: state.days.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final day = state.days[index];
                      final selected = index == state.selectedDayIndex;
                      return InkWell(
                        onTap: () =>
                            context.read<SlotPickerCubit>().selectDay(index),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: Container(
                          width: 84,
                          decoration: BoxDecoration(
                            color: selected ? colors.primary : colors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: selected ? colors.primary : colors.outline,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day.dayShort,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: selected
                                      ? colors.onPrimary.withValues(alpha: 0.85)
                                      : colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                day.dateLabel,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: selected
                                      ? colors.onPrimary
                                      : colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      Text(
                        l10n.slotSelectWindow,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final slot in state.activeDay.slots) ...[
                        _SlotCard(
                          slot: slot,
                          selected: state.selectedSlot?.id == slot.id,
                          onTap: () =>
                              context.read<SlotPickerCubit>().selectSlot(slot),
                        ),
                        const SizedBox(height: AppSpacing.xs),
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
                  child: AppButton(
                    label: l10n.slotConfirmCta,
                    onPressed: state.selectedSlot == null
                        ? null
                        : () {
                            final slot = state.selectedSlot!;
                            context.push(
                              '${AppRoutes.checkout}'
                              '?slotDate=${Uri.encodeQueryComponent(slot.dateLabel)}'
                              '&slotWindow=${Uri.encodeQueryComponent(slot.windowLabel)}'
                              '&feeCents=${slot.feeCents}',
                            );
                          },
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

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final DeliverySlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final statusLabel = switch (slot.availability) {
      SlotAvailability.full => l10n.slotStatusFull,
      SlotAvailability.limited => l10n.slotStatusLimited(slot.remainingCount),
      SlotAvailability.available =>
        slot.isPeak ? l10n.slotStatusPeak : l10n.slotStatusAvailable,
    };

    return Opacity(
      opacity: slot.isSelectable ? 1 : 0.45,
      child: Card(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: selected ? colors.primary : colors.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: slot.isSelectable ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slot.windowLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        statusLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: slot.availability == SlotAvailability.limited
                              ? colors.secondary
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  slot.feeCents == 0
                      ? l10n.slotFeeFree
                      : CurrencyFormatter.formatCents(slot.feeCents),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: slot.feeCents == 0 ? colors.primary : null,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.primary : colors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
