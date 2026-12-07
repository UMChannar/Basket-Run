import 'package:basket_run/app.dart';
import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/storage/secure_storage_service.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

class _MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  sqfliteFfiInit();

  late Database db;
  late _MockPreferencesService prefs;
  late _MockSecureStorageService secure;

  setUp(() async {
    prefs = _MockPreferencesService();
    secure = _MockSecureStorageService();

    when(() => prefs.isFirstRunDone).thenReturn(true);
    when(() => prefs.isOnboardingSeen).thenReturn(true);
    when(() => prefs.themeMode).thenReturn(ThemeMode.light);
    when(() => secure.read(SecureStorageKeys.authUserId))
        .thenAnswer((_) async => AppConstants.demoUserId);
    when(() => secure.deleteAll()).thenAnswer((_) async {});

    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );

    await initCoreDependencies(
      overrideDb: db,
      overridePrefs: prefs,
      overrideSecureStorage: secure,
    );
  });

  tearDown(() async {
    await db.close();
    await sl.reset();
  });

  testWidgets('authenticated user sees 5-tab bottom navigation shell', (
    tester,
  ) async {
    await tester.pumpWidget(const BasketRunApp());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Shop'), findsWidgets);
    expect(find.text('Lists'), findsOneWidget);
    expect(find.text('Basket'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Shop by Category'), findsOneWidget);
  });

  testWidgets('first-time user sees onboarding and Skip routes to login', (
    tester,
  ) async {
    when(() => prefs.isOnboardingSeen).thenReturn(false);
    when(() => prefs.setOnboardingSeen(true)).thenAnswer((_) async {});

    await tester.pumpWidget(const BasketRunApp());
    await tester.pumpAndSettle();

    expect(find.text('Scheduled Slots'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Basket Run'), findsOneWidget);
    expect(find.text('Send Verification Code'), findsOneWidget);
  });
}
