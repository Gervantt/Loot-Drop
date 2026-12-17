import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/deals_repository.dart';
import '../../repositories/settings_repository.dart';
import 'settings_state.dart';

export 'settings_state.dart';

/// Default store, alert email and cache size for the Settings screen.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._settings, this._deals)
    : super(SettingsState(defaultStoreId: _settings.defaultStoreId, cacheBytes: _deals.cacheSizeBytes));

  final SettingsRepository _settings;
  final DealsRepository _deals;

  /// Reads the email from secure storage (async, so not in the constructor).
  Future<void> load() async {
    final email = await _settings.readAlertEmail();
    if (isClosed) return;
    // UI: "Price alert email" tile shows the address or "Not set".
    emit(state.copyWith(alertEmail: () => email, cacheBytes: _deals.cacheSizeBytes));
  }

  Future<void> setDefaultStore(String? storeId) async {
    await _settings.saveDefaultStoreId(storeId);
    // UI: subtitle shows the chosen store.
    emit(state.copyWith(defaultStoreId: () => storeId));
  }

  /// Empty text removes the email. Throws ArgumentError when invalid.
  Future<void> saveAlertEmail(String email) async {
    await _settings.saveAlertEmail(email);
    final saved = email.trim();
    // UI: tile subtitle updates; SnackBar confirms (shown by the dialog caller).
    emit(state.copyWith(alertEmail: () => saved.isEmpty ? null : saved));
  }

  Future<void> clearCache() async {
    await _deals.clearCache();
    // UI: size line drops to 0 KB.
    emit(state.copyWith(cacheBytes: _deals.cacheSizeBytes));
  }

  /// Called when the Settings tab is shown, the cache may have grown.
  void refreshCacheSize() => emit(state.copyWith(cacheBytes: _deals.cacheSizeBytes));
}
