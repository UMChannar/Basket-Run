import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/support/data/datasources/support_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late SupportLocalDataSourceImpl dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      clock: const SystemClock(),
      customPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    notifier = DbChangeNotifier();
    dataSource = SupportLocalDataSourceImpl(
      db: db,
      changeNotifier: notifier,
      clock: const SystemClock(),
      uuid: const Uuid(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test(
    'sendUserPrompt stores user + bot reply and creates ticket on escalation',
    () async {
      await dataSource.sendUserPrompt(
        prompt: 'Speak to human',
        activeOrderId: 'ord_active_1048',
        activeOrderNumber: 'BR-1048',
      );

      final messages = await dataSource.getMessages();
      // 1 seeded greeting + 1 user message + 1 bot reply
      expect(messages, hasLength(3));
      expect(messages.last.sender, 'bot');
      expect(messages.last.cardType, 'ticket_created');

      final tickets = await db.query(DbTables.supportTickets);
      expect(tickets, hasLength(1));
    },
  );
}
