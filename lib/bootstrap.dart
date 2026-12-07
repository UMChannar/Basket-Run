import 'dart:ui';

import 'package:basket_run/app.dart';
import 'package:basket_run/core/bloc/app_bloc_observer.dart';
import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error(
      'FlutterError caught',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Platform error caught', error: error, stackTrace: stack);
    return true;
  };

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  Bloc.observer = const AppBlocObserver();

  await initCoreDependencies();

  runApp(const BasketRunApp());
}
