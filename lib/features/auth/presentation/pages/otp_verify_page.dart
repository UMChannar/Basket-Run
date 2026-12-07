import 'package:basket_run/core/di/injection.dart';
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

class OtpVerifyPage extends StatelessWidget {
  const OtpVerifyPage({required this.phoneNumber, super.key});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => sl<LoginBloc>(),
      child: _OtpVerifyView(phoneNumber: phoneNumber),
    );
  }
}

class _OtpVerifyView extends StatefulWidget {
  const _OtpVerifyView({required this.phoneNumber});

  final String phoneNumber;

  @override
  State<_OtpVerifyView> createState() => _OtpVerifyViewState();
}

class _OtpVerifyViewState extends State<_OtpVerifyView> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginBloc>().add(
      OtpSubmitted(phoneNumber: widget.phoneNumber, code: _codeController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == LoginStatus.authenticated && state.user != null) {
          context.read<AuthCubit>().setAuthenticated(state.user!);
        } else if (state.status == LoginStatus.failure &&
            state.failure != null) {
          AppSnackBar.showError(context, state.failure!.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.otpTitle)),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.otpHeading,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.otpSentTo(widget.phoneNumber),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _codeController,
                    label: l10n.otpCodeLabel,
                    hintText: l10n.otpCodeHint,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    validator: Validators.otpCode,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.otpResendPrompt,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          AppSnackBar.showInfo(context, l10n.otpResentSnack);
                        },
                        child: Text(l10n.otpResendAction),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BlocSelector<LoginBloc, LoginState, bool>(
                    selector: (state) => state.status == LoginStatus.loading,
                    builder: (context, isLoading) => AppButton(
                      label: l10n.otpVerifyCta,
                      isLoading: isLoading,
                      onPressed: _verify,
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
