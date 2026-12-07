import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/app_router.dart';
import 'package:basket_run/core/theme/app_theme.dart';
import 'package:basket_run/core/theme/theme_cubit.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_event.dart';
import 'package:basket_run/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BasketRunApp extends StatefulWidget {
  const BasketRunApp({this.router, super.key});

  final GoRouter? router;

  @override
  State<BasketRunApp> createState() => _BasketRunAppState();
}

class _BasketRunAppState extends State<BasketRunApp> {
  late final AuthCubit _authCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authCubit = sl<AuthCubit>()..checkSession();
    _router = widget.router ?? createAppRouter(authCubit: _authCubit);
  }

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<CartBloc>(
          create: (_) => sl<CartBloc>()..add(const CartSubscriptionRequested()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            routerConfig: _router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
