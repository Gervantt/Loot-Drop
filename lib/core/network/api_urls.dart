/// Every URL the app talks to, in one place.
abstract final class ApiUrls {
  static const String site = 'https://www.cheapshark.com';
  static const String base = '$site/api/1.0';

  /// Opens a deal in the store's web page. [dealID] is already URL-encoded
  /// by CheapShark, so it is inserted as is.
  static String redirect(String dealID) => '$site/redirect?dealID=$dealID';

  /// Store images come as relative paths ("/img/stores/icons/0.png").
  static String storeAsset(String path) => path.isEmpty ? '' : '$site$path';

  /// Wide 460×215 Steam header, nicer than CheapShark's small thumb.
  static String steamHeader(String steamAppID) =>
      'https://cdn.cloudflare.steamstatic.com/steam/apps/$steamAppID/header.jpg';

  /// Best image for a game: the Steam header when we know the Steam app id,
  /// otherwise the CheapShark thumb.
  static String gameImage({String? steamAppID, required String thumb}) {
    final hasSteam = steamAppID != null && steamAppID.isNotEmpty && steamAppID != '0';
    return hasSteam ? steamHeader(steamAppID) : thumb;
  }
}
