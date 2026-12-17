import 'package:equatable/equatable.dart';

/// Everything the Settings screen shows except dark mode (that is ThemeCubit).
class SettingsState extends Equatable {
  const SettingsState({this.defaultStoreId, this.alertEmail, this.cacheBytes = 0});

  /// null = All stores.
  final String? defaultStoreId;

  /// null = no price alerts.
  final String? alertEmail;

  /// Size of the saved deals and stores.
  final int cacheBytes;

  SettingsState copyWith({
    String? Function()? defaultStoreId,
    String? Function()? alertEmail,
    int? cacheBytes,
  }) {
    // Nullable fields take a function so "set to null" differs from "keep".
    return SettingsState(
      defaultStoreId: defaultStoreId != null ? defaultStoreId() : this.defaultStoreId,
      alertEmail: alertEmail != null ? alertEmail() : this.alertEmail,
      cacheBytes: cacheBytes ?? this.cacheBytes,
    );
  }

  @override
  List<Object?> get props => [defaultStoreId, alertEmail, cacheBytes];
}
