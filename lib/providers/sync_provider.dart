import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cloud_data_service.dart';
import '../services/sync_service.dart';
import 'database_provider.dart';

final cloudDataServiceProvider = Provider<CloudDataService>((ref) {
  return CloudDataService();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.watch(cloudDataServiceProvider),
    ref.watch(databaseProvider),
  );
});
