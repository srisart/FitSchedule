import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> initializeDatabaseFactory() async {
  if (kIsWeb) {
    databaseFactory = createDatabaseFactoryFfiWeb(
      noWebWorker: true,
      options: SqfliteFfiWebOptions(
        sqlite3WasmUri: Uri.base.resolve('sqlite3.wasm'),
      ),
    );
    return;
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.windows:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    default:
      break;
  }
}
