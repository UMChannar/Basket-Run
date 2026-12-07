import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/utils/validators.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_text_field.dart';
import 'package:basket_run/features/auth/domain/entities/delivery_address.dart';
import 'package:flutter/material.dart';

class AddressFormResult {
  const AddressFormResult({
    this.id,
    required this.label,
    required this.street,
    required this.city,
    this.notes,
    required this.isDefault,
  });

  final String? id;
  final String label;
  final String street;
  final String city;
  final String? notes;
  final bool isDefault;
}

Future<AddressFormResult?> showAddressFormSheet(
  BuildContext context, {
  DeliveryAddress? initial,
}) {
  return showModalBottomSheet<AddressFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddressFormSheet(initial: initial),
  );
}

class _AddressFormSheet extends StatefulWidget {
  const _AddressFormSheet({this.initial});

  final DeliveryAddress? initial;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _notesCtrl;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.initial?.label ?? '');
    _streetCtrl = TextEditingController(text: widget.initial?.street ?? '');
    _cityCtrl = TextEditingController(text: widget.initial?.city ?? '');
    _notesCtrl = TextEditingController(text: widget.initial?.notes ?? '');
    _isDefault = widget.initial?.isDefault ?? true;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      AddressFormResult(
        id: widget.initial?.id,
        label: _labelCtrl.text.trim(),
        street: _streetCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        isDefault: _isDefault,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initial == null
                    ? l10n.addressNewTitle
                    : l10n.addressEditTitle,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _labelCtrl,
                label: l10n.addressLabelField,
                validator: (v) => Validators.requiredField(v, label: 'Label'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _streetCtrl,
                label: l10n.addressStreetField,
                validator: (v) => Validators.requiredField(v, label: 'Street'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _cityCtrl,
                label: l10n.addressCityField,
                validator: (v) => Validators.requiredField(v, label: 'City'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                controller: _notesCtrl,
                label: l10n.addressNotesField,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xs),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.addressMakeDefault),
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(label: l10n.actionSave, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
