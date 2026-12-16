import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lootdrop/models/deal.dart';

import 'fakes.dart';

/// A pretend CheapShark server for widget tests. Flip [online] to simulate
/// losing the connection; every request is recorded in [requests].
class FakeBackend {
  FakeBackend({List<Deal>? deals, this.online = true}) : deals = deals ?? fakeDeals(5);

  List<Deal> deals;
  bool online;
  final List<Uri> requests = [];

  late final http.Client client = MockClient((request) async {
    requests.add(request.url);
    if (!online) throw const SocketException('offline');
    final path = request.url.path;
    if (path.endsWith('/deals')) return _json(_filteredDeals(request.url).map((d) => d.toJson()).toList());
    if (path.endsWith('/stores')) return _json(_stores);
    if (path.endsWith('/games')) {
      final ids = request.url.queryParameters['ids'];
      if (ids != null) return _json({for (final id in ids.split(',')) id: _game(id)});
      return _json(_game(request.url.queryParameters['id']!));
    }
    return http.Response('not found', 404);
  });

  int requestsTo(String path) => requests.where((u) => u.path.endsWith(path)).length;

  List<Deal> _filteredDeals(Uri url) {
    if (url.queryParameters['pageNumber'] != '0') return const [];
    final title = url.queryParameters['title']?.toLowerCase();
    return title == null ? deals : deals.where((d) => d.title.toLowerCase().contains(title)).toList();
  }

  Map<String, dynamic> _game(String id) {
    final deal = deals.firstWhere((d) => d.gameID == id, orElse: () => fakeDeal(id));
    return {
      'info': {'title': deal.title, 'steamAppID': null, 'thumb': ''},
      'cheapestPriceEver': {'price': '3.99', 'date': 1741910400},
      'deals': [
        {
          'storeID': '1',
          'dealID': 'a-$id',
          'price': '${deal.salePrice}',
          'retailPrice': '19.99',
          'savings': '75',
        },
        {'storeID': '7', 'dealID': 'b-$id', 'price': '9.99', 'retailPrice': '19.99', 'savings': '50'},
      ],
    };
  }

  static final List<Map<String, dynamic>> _stores = [
    {'storeID': '1', 'storeName': 'Steam', 'isActive': 1},
    {'storeID': '7', 'storeName': 'GOG', 'isActive': 1},
    {'storeID': '25', 'storeName': 'Epic Games Store', 'isActive': 1},
  ];

  static http.Response _json(Object body) =>
      http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});
}
