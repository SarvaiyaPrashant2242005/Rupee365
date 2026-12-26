import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// Overridden inside [ProviderScope] in `main.dart` after async initialization.
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
    'storageServiceProvider must be overridden in main()',
  );
});

/// Singleton Drift SQLite database provider, disposed automatically with container.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Local notification scheduling service.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
