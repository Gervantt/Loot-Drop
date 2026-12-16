import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/models/game_detail.dart';
import 'package:lootdrop/models/store.dart';
import 'package:lootdrop/models/store_price.dart';

void main() {
  group('GameDetail.fromJson', () {
    final json = <String, dynamic>{
      'info': {'title': 'LEGO Batman', 'steamAppID': null, 'thumb': 'https://example.com/t.jpg'},
      'cheapestPriceEver': {'price': '2.28', 'date': 1759177295},
      'deals': [
        {'storeID': '21', 'dealID': 'b', 'price': '2.99', 'retailPrice': '19.99', 'savings': '85.04'},
        {'storeID': '15', 'dealID': 'a', 'price': 2.49, 'retailPrice': 19.99, 'savings': 87.5},
        'not an object',
      ],
    };

    test('parses info, cheapest ever and sorts deals by price', () {
      final detail = GameDetail.fromJson(json, gameID: '612');
      expect(detail.gameID, '612');
      expect(detail.title, 'LEGO Batman');
      expect(detail.steamAppID, isNull);
      expect(detail.cheapestPriceEver, 2.28);
      expect(detail.cheapestPriceDate, DateTime.fromMillisecondsSinceEpoch(1759177295 * 1000));
      expect(detail.deals.map((d) => d.storeID), ['15', '21']);
      expect(detail.bestDeal?.price, 2.49);
    });

    test('missing sections give an empty but valid detail', () {
      final detail = GameDetail.fromJson(const {}, gameID: '1');
      expect(detail.title, 'Unknown game');
      expect(detail.deals, isEmpty);
      expect(detail.bestDeal, isNull);
      expect(detail.cheapestPriceDate, isNull);
    });

    test('Equatable equality', () {
      expect(GameDetail.fromJson(json, gameID: '612'), GameDetail.fromJson(json, gameID: '612'));
      expect(GameDetail.fromJson(json, gameID: '612'), isNot(GameDetail.fromJson(json, gameID: '613')));
    });
  });

  group('StorePrice', () {
    test('builds the CheapShark redirect url', () {
      final price = StorePrice.fromJson(const {'dealID': 'x%2By', 'price': '1.00'});
      expect(price.redirectUrl, 'https://www.cheapshark.com/redirect?dealID=x%2By');
      expect(price.retailPrice, 0);
    });
  });

  group('Store.fromJson', () {
    test('prefixes relative image paths and reads isActive as a number', () {
      final store = Store.fromJson(const {
        'storeID': '1',
        'storeName': 'Steam',
        'isActive': 1,
        'images': {'logo': '/img/stores/logos/0.png', 'icon': '/img/stores/icons/0.png'},
      });
      expect(store.logoUrl, 'https://www.cheapshark.com/img/stores/logos/0.png');
      expect(store.isActive, isTrue);
      expect(Store.fromJson(store.toJson()), store);
    });

    test('missing images and isActive do not crash', () {
      final store = Store.fromJson(const {'storeID': '9', 'storeName': 'gog'});
      expect(store.iconUrl, '');
      expect(store.isActive, isFalse);
      expect(store.initial, 'G');
    });
  });
}
