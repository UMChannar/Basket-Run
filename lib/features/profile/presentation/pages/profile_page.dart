import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/theme/theme_cubit.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/core/widgets/app_text_field.dart';
import 'package:basket_run/core/widgets/confirm_dialog.dart';
import 'package:basket_run/features/auth/domain/usecases/update_profile.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = sl<PreferencesService>().notificationsEnabled;
  }

  Future<void> _editProfile(BuildContext context, AuthState authState) async {
    final user = authState.user;
    if (user == null) return;

    final l10n = context.l10n;
    final updated = await showDialog<({String name, String email})>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initialName: user.name,
        initialEmail: user.email ?? '',
      ),
    );

    if (updated != null && context.mounted) {
      final result = await sl<UpdateProfile>()(
        UpdateProfileParams(name: updated.name, email: updated.email),
      );
      if (context.mounted) {
        switch (result) {
          case Ok(:final value):
            context.read<AuthCubit>().setAuthenticated(value);
            AppSnackBar.showSuccess(context, l10n.profileUpdatedSnack);
          case Err(:final failure):
            AppSnackBar.showError(context, failure.message);
        }
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.profileSignOutTitle,
      message: l10n.profileSignOutMessage,
      confirmLabel: l10n.profileSignOutCta,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // User Header Card
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                final name = authState.user?.name ?? 'Basket Runner';
                final phone = authState.user?.phone ?? '+1 (415) 890-4421';
                final initials = name
                    .split(' ')
                    .where((p) => p.isNotEmpty)
                    .take(2)
                    .map((p) => p[0].toUpperCase())
                    .join();

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initials.isEmpty ? 'BR' : initials,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                phone,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: () => _editProfile(context, authState),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                          ),
                          child: Text(l10n.actionEdit),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            // Account Links
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Text('📍', style: TextStyle(fontSize: 20)),
                    title: Text(l10n.addressBookTitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.addresses),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Text('📋', style: TextStyle(fontSize: 20)),
                    title: Text(l10n.listsTitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go(AppRoutes.lists),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Text('📦', style: TextStyle(fontSize: 20)),
                    title: Text(l10n.ordersTitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go(AppRoutes.orders),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Text('🤖', style: TextStyle(fontSize: 20)),
                    title: Text(l10n.supportHubTitle),
                    subtitle: Text(l10n.supportBotTagline),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.supportHub),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Preferences: Theme & Notifications
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileAppearance,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, mode) {
                        return SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l10n.themeLight),
                              icon: const Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l10n.themeDark),
                              icon: const Icon(Icons.dark_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l10n.themeSystem),
                              icon: const Icon(Icons.brightness_auto_outlined),
                            ),
                          ],
                          selected: {mode},
                          onSelectionChanged: (selection) {
                            context.read<ThemeCubit>().setThemeMode(
                              selection.first,
                            );
                          },
                        );
                      },
                    ),
                    const Divider(height: AppSpacing.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.profileNotifications),
                      subtitle: Text(l10n.profileNotificationsSub),
                      value: _notificationsEnabled,
                      onChanged: (value) async {
                        setState(() => _notificationsEnabled = value);
                        await sl<PreferencesService>().setNotificationsEnabled(
                          value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.profileSignOutCta,
              variant: AppButtonVariant.outlined,
              icon: Icons.logout_rounded,
              onPressed: () => _confirmSignOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialName,
    required this.initialEmail,
  });

  final String initialName;
  final String initialEmail;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.profileEditTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(controller: _nameCtrl, label: l10n.profileNameLabel),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: _emailCtrl,
              label: l10n.profileEmailLabel,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: Text(l10n.actionCancel),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context)
                        .pop((name: _nameCtrl.text, email: _emailCtrl.text)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: Text(l10n.actionSave),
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
