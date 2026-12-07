import 'package:basket_run/core/constants/db_tables.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/error/exceptions.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/support/data/models/support_message_model.dart';
import 'package:basket_run/features/support/domain/services/support_bot_engine.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class SupportLocalDataSource {
  Stream<List<SupportMessageModel>> watchMessages();
  Future<List<SupportMessageModel>> getMessages();
  Future<void> sendUserPrompt({
    required String prompt,
    String? activeOrderId,
    String? activeOrderNumber,
    String? activeSlotWindow,
  });
}

final class SupportLocalDataSourceImpl implements SupportLocalDataSource {
  const SupportLocalDataSourceImpl({
    required this._db,
    required this._changeNotifier,
    required this._clock,
    required this._uuid,
  });

  final Database _db;
  final DbChangeNotifier _changeNotifier;
  final Clock _clock;
  final Uuid _uuid;

  @override
  Stream<List<SupportMessageModel>> watchMessages() async* {
    yield await getMessages();
    await for (final _ in _changeNotifier.watchTable(
      DbTables.supportMessages,
    )) {
      yield await getMessages();
    }
  }

  @override
  Future<List<SupportMessageModel>> getMessages() async {
    final rows = await _db.query(
      DbTables.supportMessages,
      orderBy: 'created_at ASC',
    );
    return rows.map(SupportMessageModel.fromMap).toList();
  }

  @override
  Future<void> sendUserPrompt({
    required String prompt,
    String? activeOrderId,
    String? activeOrderNumber,
    String? activeSlotWindow,
  }) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Type a message or pick a quick topic.');
    }

    final nowMs = _clock.nowUtc().millisecondsSinceEpoch;
    final reply = SupportBotEngine.respond(
      prompt: trimmed,
      activeOrderNumber: activeOrderNumber,
      activeSlotWindow: activeSlotWindow,
    );

    await _db.transaction((txn) async {
      await txn.insert(DbTables.supportMessages, {
        'id': _uuid.v4(),
        'order_id': activeOrderId,
        'sender': 'user',
        'text': trimmed,
        'card_type': null,
        'card_payload': null,
        'created_at': nowMs,
      });

      await txn.insert(DbTables.supportMessages, {
        'id': _uuid.v4(),
        'order_id': activeOrderId,
        'sender': 'bot',
        'text': reply.text,
        'card_type': reply.cardType.dbValue,
        'card_payload': reply.cardPayload,
        'created_at': nowMs + 1,
      });

      if (reply.createsTicket) {
        await txn.insert(DbTables.supportTickets, {
          'id': _uuid.v4(),
          'order_id': activeOrderId,
          'subject': trimmed,
          'status': 'open',
          'created_at': nowMs + 1,
        });
      }
    });

    _changeNotifier.notifyTableChanged(DbTables.supportMessages);
  }
}
