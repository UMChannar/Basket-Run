import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/database/migrations.dart';
import 'package:basket_run/core/database/seed_data.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static Future<Database> open({
    required Clock clock,
    String? customPath,
    DatabaseFactory? factory,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final path =
        customPath ??
        p.join(await dbFactory.getDatabasesPath(), AppConstants.dbName);

    return dbFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: AppConstants.dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _runMigrations(db, 0, version);
          await seedInitialData(db, clock.nowUtc().millisecondsSinceEpoch);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          await _runMigrations(db, oldVersion, newVersion);
        },
      ),
    );
  }

  static Future<void> _runMigrations(
    Database db,
    int fromVersion,
    int toVersion,
  ) async {
    for (var v = fromVersion + 1; v <= toVersion; v++) {
      final statements = dbMigrations[v];
      if (statements == null) continue;
      for (final sql in statements) {
        await db.execute(sql);
      }
    }
  }
}
