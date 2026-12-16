/// Static facts about the app, kept in one place.
abstract final class AppInfo {
  static const String name = 'LootDrop';
  static const String version = '1.0.0';
  static const int build = 1;

  /// CheapShark rejects generic User-Agents, so every request names the app.
  static const String userAgent = 'LootDrop/$version (Flutter; kz.narxoz.lootdrop)';
}
