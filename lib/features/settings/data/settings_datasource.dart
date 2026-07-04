import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/hive_service.dart';

final settingsDataSourceProvider = Provider<SettingsDataSource>((ref) {
  final hiveService = ref.read(hiveServiceProvider);
  return SettingsDataSource(hiveService: hiveService);
});

class SettingsDataSource {
  final HiveCacheService _hiveService;

  SettingsDataSource({required HiveCacheService hiveService})
      : _hiveService = hiveService;

  Future<void> setThemeMode(String mode) => _hiveService.setThemeMode(mode);
  String? getThemeMode() => _hiveService.getThemeMode();
}
