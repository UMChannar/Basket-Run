import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/utils/validators.dart';
import 'package:basket_run/core/widgets/app_button.dart';
import 'package:basket_run/core/widgets/app_snackbar.dart';
import 'package:basket_run/core/widgets/app_text_field.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_bloc.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_event.dart';
import 'package:basket_run/features/auth/presentation/bloc/login_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PhoneLoginPage extends StatelessWidget {
  const PhoneLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => sl<LoginBloc>(),
      child: const _PhoneLoginView(),
    );
  }
}

class _PhoneLoginView extends StatefulWidget {
  const _PhoneLoginView();

  @override
  State<_PhoneLoginView> createState() => _PhoneLoginViewState();
}

class _PhoneLoginViewState extends State<_PhoneLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController(text: '+1 (415) 890-4421');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submitPhone() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginBloc>().add(PhoneOtpRequested(_phoneController.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == LoginStatus.otpSent) {
          context.push(
            '${AppRoutes.otp}?phone=${Uri.encodeQueryComponent(state.phoneNumber)}',
          );
        } else if (state.status == LoginStatus.authenticated &&
            state.user != null) {
          context.read<AuthCubit>().setAuthenticated(state.user!);
        } else if (state.status == LoginStatus.failure &&
            state.failure != null) {
          AppSnackBar.showError(context, state.failure!.message);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      alignment: Alignment.center,
                      child: const Text('📱', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.loginTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.loginSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _phoneController,
                    label: l10n.loginPhoneLabel,
                    hintText: l10n.loginPhoneHint,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    validator: Validators.phoneNumber,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.loginSmsHelper,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  BlocSelector<LoginBloc, LoginState, bool>(
                    selector: (state) => state.status == LoginStatus.loading,
                    builder: (context, isLoading) => AppButton(
                      label: l10n.loginSendOtp,
                      isLoading: isLoading,
                      onPressed: _submitPhone,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Text(
                          l10n.loginOrContinue,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BlocSelector<LoginBloc, LoginState, bool>(
                    selector: (state) => state.status == LoginStatus.loading,
                    builder: (context, isLoading) => AppButton(
                      label: l10n.loginDemoMode,
                      icon: Icons.auto_awesome_rounded,
                      variant: AppButtonVariant.tonal,
                      isLoading: isLoading,
                      onPressed: () => context.read<LoginBloc>().add(
                        const DemoSignInRequested(),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.loginTerms,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
