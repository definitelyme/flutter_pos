import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_pos/core/data/export.dart';

Future<DatabaseService> setUpTestDatabase() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final testDatabase = await openDatabase(inMemoryDatabasePath, version: 1);
  final appDatabase = DatabaseService.instance;
  await appDatabase.initTestDatabase(testDatabase: testDatabase);

  return appDatabase;
}
