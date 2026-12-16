import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lootdrop/core/network/api_exception.dart';
import 'package:lootdrop/models/deal_filters.dart';
import 'package:lootdrop/services/cheapshark_api.dart';

void main() {
  const dealsBody =
      '[{"dealID":"d1","gameID":"612","title":"Ember Frontier","storeID":"1",'
      '"salePrice":"4.99","normalPrice":"19.99","savings":"75.0","releaseDate":1706832000}]';

  group('CheapSharkApi.fetchDeals', () {
    test('200 → parsed deals, sends filters and a User-Agent', () async {
      late http.Request sent;
      final api = CheapSharkApi(
        MockClient((request) async {
          sent = request;
          return http.Response(dealsBody, 200);
        }),
      );

      final deals = await api.fetchDeals(
        filters: const DealFilters(storeId: '1', maxPrice: 5, query: 'ember', sort: DealSort.lowestPrice),
        page: 2,
      );

      expect(deals.single.title, 'Ember Frontier');
      expect(deals.single.salePrice, 4.99);
      expect(sent.url.path, '/api/1.0/deals');
      expect(sent.url.queryParameters, {
        'pageNumber': '2',
        'pageSize': '30',
        'sortBy': 'Price',
        'storeID': '1',
        'upperPrice': '5',
        'title': 'ember',
      });
      expect(sent.headers['User-Agent'], startsWith('LootDrop/'));
    });

    test('500 → ApiException with the status code', () async {
      final api = CheapSharkApi(MockClient((_) async => http.Response('oops', 500)));
      await expectLater(
        api.fetchDeals(filters: const DealFilters()),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500)),
      );
    });

    test('socket error → ApiException about the connection', () async {
      final api = CheapSharkApi(MockClient((_) => throw const SocketException('offline')));
      await expectLater(
        api.fetchDeals(filters: const DealFilters()),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('internet'))),
      );
    });

    test('timeout, client error and bad JSON all become ApiException', () async {
      final failures = <Future<http.Response> Function()>[
        () => throw TimeoutException('slow'),
        () => throw http.ClientException('closed'),
        () async => http.Response('not json', 200),
        () async => http.Response('{"error":"object instead of list"}', 200),
      ];
      for (final fail in failures) {
        final api = CheapSharkApi(MockClient((_) => fail()));
        await expectLater(api.fetchDeals(filters: const DealFilters()), throwsA(isA<ApiException>()));
      }
    });
  });

  group('CheapSharkApi.fetchGame', () {
    test('200 → detail; unknown id ([] body) → ApiException', () async {
      final body = jsonEncode({
        'info': {'title': 'LEGO Batman', 'steamAppID': null, 'thumb': ''},
        'cheapestPriceEver': {'price': '2.28', 'date': 1759177295},
        'deals': [
          {'storeID': '15', 'dealID': 'a', 'price': '2.49', 'retailPrice': '19.99', 'savings': '87.5'},
        ],
      });
      final api = CheapSharkApi(
        MockClient((r) async => http.Response(r.url.queryParameters['id'] == '612' ? body : '[]', 200)),
      );

      final detail = await api.fetchGame('612');
      expect(detail.title, 'LEGO Batman');
      expect(detail.bestDeal?.price, 2.49);
      await expectLater(api.fetchGame('0'), throwsA(isA<ApiException>()));
    });

    test('fetchGames returns a map keyed by game id', () async {
      final api = CheapSharkApi(
        MockClient((r) async {
          expect(r.url.queryParameters['ids'], '1,2');
          return http.Response(
            jsonEncode({
              '1': {
                'info': {'title': 'A'},
                'deals': [],
              },
              '2': {
                'info': {'title': 'B'},
                'deals': [],
              },
            }),
            200,
          );
        }),
      );
      final games = await api.fetchGames(['1', '2']);
      expect(games.keys, ['1', '2']);
      expect(games['2']?.title, 'B');
    });
  });

  test('fetchStores parses the store list', () async {
    final api = CheapSharkApi(
      MockClient(
        (_) async => http.Response(
          '[{"storeID":"1","storeName":"Steam","isActive":1,"images":{"icon":"/img/stores/icons/0.png"}}]',
          200,
        ),
      ),
    );
    final stores = await api.fetchStores();
    expect(stores.single.storeName, 'Steam');
    expect(stores.single.iconUrl, 'https://www.cheapshark.com/img/stores/icons/0.png');
  });
}
