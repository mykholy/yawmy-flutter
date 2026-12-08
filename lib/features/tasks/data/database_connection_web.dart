import 'package:drift/drift.dart';

/// Web keeps its existing preferences adapter until WASM assets are packaged.
QueryExecutor openTaskDatabase() =>
    throw UnsupportedError('Native SQLite is not available on web');
