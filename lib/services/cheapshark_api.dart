import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/app_info.dart';
import '../core/network/api_exception.dart';
import '../core/network/api_urls.dart';
import '../models/deal.dart';
import '../models/deal_filters.dart';
import '../models/game_detail.dart';
import '../models/store.dart';

/// HTTP client for the CheapShark REST API (no key needed).
/// Every public method either returns parsed models or throws [ApiException].
class CheapSharkApi {
  /// The client is injected so tests can pass a MockClient.
  CheapSharkApi(this._client);

  final http.Client _client;

  static const Duration timeout = Duration(seconds: 10);
  static const int pageSize = 30;

  /// CheapShark accepts at most 25 ids per /games?ids= request.
  static const int maxIdsPerRequest = 25;

  /// GET /deals → one page of the feed.
  Future<List<Deal>> fetchDeals({required DealFilters filters, int page = 0}) async {
    final json = await _getJson('/deals', {
      'pageNumber': '$page',
      'pageSize': '$pageSize',
      'sortBy': filters.sort.apiValue,
      if (filters.storeId != null) 'storeID': filters.storeId!,
      if (filters.maxPrice != null) 'upperPrice': filters.maxPrice!.toStringAsFixed(0),
      if (filters.query.isNotEmpty) 'title': filters.query,
    });
    return _parse(() => (json as List).whereType<Map<String, dynamic>>().map(Deal.fromJson).toList());
  }

  /// GET /games?id= → title, cheapest price ever and every store's price.
  Future<GameDetail> fetchGame(String gameID) async {
    final json = await _getJson('/games', {'id': gameID});
    // An unknown id comes back as an empty list instead of an object.
    if (json is! Map<String, dynamic> || json['info'] == null) {
      throw const ApiException('This game is not on CheapShark any more.');
    }
    return _parse(() => GameDetail.fromJson(json, gameID: gameID));
  }

  /// GET /games?ids=a,b,c → current prices for several games at once
  /// (used to refresh the Watchlist without one request per game).
  Future<Map<String, GameDetail>> fetchGames(List<String> gameIDs) async {
    if (gameIDs.isEmpty) return const {};
    final ids = gameIDs.take(maxIdsPerRequest).join(',');
    final json = await _getJson('/games', {'ids': ids});
    if (json is! Map<String, dynamic>) return const {};
    return _parse(
      () => {
        for (final entry in json.entries)
          if (entry.value is Map<String, dynamic>)
            entry.key: GameDetail.fromJson(entry.value as Map<String, dynamic>, gameID: entry.key),
      },
    );
  }

  /// GET /stores → all stores with names and logo paths.
  Future<List<Store>> fetchStores() async {
    final json = await _getJson('/stores', const {});
    return _parse(() => (json as List).whereType<Map<String, dynamic>>().map(Store.fromJson).toList());
  }

  /// The single place where HTTP happens. Every failure becomes an
  /// [ApiException] with a message the UI can show next to a Retry button.
  Future<Object?> _getJson(String path, Map<String, String> query) async {
    final uri = Uri.parse('${ApiUrls.base}$path').replace(queryParameters: query.isEmpty ? null : query);
    try {
      final response = await _client
          .get(uri, headers: const {'User-Agent': AppInfo.userAgent, 'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw ApiException(_messageForStatus(response.statusCode), statusCode: response.statusCode);
      }
      // bodyBytes + utf8: http would fall back to latin1 without a charset header.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SocketException {
      throw const ApiException('No internet connection. Check Wi-Fi or mobile data and try again.');
    } on TimeoutException {
      throw const ApiException('CheapShark is taking too long to answer. Try again.');
    } on http.ClientException {
      throw const ApiException('We couldn’t reach CheapShark. Check your connection and try again.');
    } on FormatException {
      throw const ApiException('CheapShark sent data we couldn’t read. Try again later.');
    }
  }

  /// Turns a wrongly typed field (e.g. a string where a list was expected)
  /// into an [ApiException] instead of crashing the app.
  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on TypeError {
      throw const ApiException('CheapShark sent data we couldn’t read. Try again later.');
    }
  }

  static String _messageForStatus(int code) => switch (code) {
    429 => 'Too many requests. Wait a moment and try again.',
    >= 500 => 'CheapShark is having trouble right now ($code). Try again later.',
    _ => 'Request failed ($code). Try again.',
  };
}
