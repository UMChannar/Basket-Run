import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/confirm_dialog.dart';
import 'package:basket_run/core/widgets/empty_view.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_bloc.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/address_book_state.dart';
import 'package:basket_run/features/auth/presentation/widgets/address_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressBookPage extends StatelessWidget {
  const AddressBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AddressBookBloc>(
      create: (_) => sl<AddressBookBloc>()..add(const AddressBookStarted()),
      child: const _AddressBookView(),
    );
  }
}

class _AddressBookView extends StatelessWidget {
  const _AddressBookView();

  Future<void> _openForm(
    BuildContext context, {
    DeliveryAddress? initial,
  }) async {
    final result = await showAddressFormSheet(context, initial: initial);
    if (result == null || !context.mounted) return;
    context.read<AddressBookBloc>().add(
      AddressSaved(
        id: result.id,
        label: result.label,
        street: result.street,
        city: result.city,
        notes: result.notes,
        isDefault: result.isDefault,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DeliveryAddress address,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.addressDeleteTitle,
      message: l10n.addressDeleteMessage,
      confirmLabel: l10n.actionDelete,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<AddressBookBloc>().add(AddressDeleted(address.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addressBookTitle)),
      body: SafeArea(
        child: BlocBuilder<AddressBookBloc, AddressBookState>(
          builder: (context, state) {
            return switch (state.status) {
              AddressBookStatus.initial ||
              AddressBookStatus.loading => const LoadingView(),
              AddressBookStatus.failure => ErrorView(
                message: state.failure?.message ?? l10n.errorGeneric,
                onRetry: () => context.read<AddressBookBloc>().add(
                  const AddressBookStarted(),
                ),
              ),
              AddressBookStatus.empty => EmptyView(
                emoji: '📍',
                title: l10n.addressEmptyTitle,
                subtitle: l10n.addressEmptySubtitle,
                actionLabel: l10n.addressAddNew,
                onAction: () => _openForm(context),
              ),
              AddressBookStatus.success => Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Row(
                            children: [
                              const Text('📍'),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  l10n.addressBookBanner,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final address in state.addresses) ...[
                          _AddressCard(
                            address: address,
                            onSelectDefault: () => context
                                .read<AddressBookBloc>()
                                .add(AddressDefaultSelected(address.id)),
                            onEdit: () => _openForm(context, initial: address),
                            onDelete: () => _confirmDelete(context, address),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: AppButton(
                      label: l10n.addressAddNew,
                      icon: Icons.add_location_alt_outlined,
                      onPressed: () => _openForm(context),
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

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onSelectDefault,
    required this.onEdit,
    required this.onDelete,
  });

  final DeliveryAddress address;
  final VoidCallback onSelectDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: address.isDefault ? colors.primary : colors.outline,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  address.label.toLowerCase().contains('office') ? '🏢' : '🏠',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    address.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (address.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      l10n.addressDefaultBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  TextButton(
                    onPressed: onSelectDefault,
                    child: Text(l10n.addressSetDefault),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${address.street}\n${address.city}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (address.notes != null && address.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '📝 ${address.notes!}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(l10n.actionEdit),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: colors.error,
                  ),
                  label: Text(
                    l10n.actionDelete,
                    style: TextStyle(color: colors.error),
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
