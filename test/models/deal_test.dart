import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/core/utils/json_parse.dart';
import 'package:lootdrop/models/deal.dart';

void main() {
  group('toDoubleSafe', () {
    test('handles strings, ints, doubles, null and garbage', () {
      expect(toDoubleSafe('9.99'), 9.99);
      expect(toDoubleSafe(10), 10.0);
      expect(toDoubleSafe(4.5), 4.5);
      expect(toDoubleSafe(null), 0);
      expect(toDoubleSafe('abc'), 0);
      expect(toDoubleSafe(<int>[]), 0);
    });
  });

  group('Deal.fromJson', () {
    final stringJson = <String, dynamic>{
      'dealID': 'abc%3D',
      'gameID': '612',
      'title': 'Ember Frontier',
      'storeID': '1',
      'salePrice': '4.99',
      'normalPrice': '19.99',
      'savings': '75.037519',
      'metacriticScore': '86',
      'steamRatingText': 'Very Positive',
      'steamAppID': '12345',
      'thumb': 'https://example.com/t.jpg',
      'releaseDate': 1706832000,
      'lastChange': 1797534243,
      'dealRating': '9.5',
    };

    test('parses string prices (the normal CheapShark format)', () {
      final deal = Deal.fromJson(stringJson);
      expect(deal.salePrice, 4.99);
      expect(deal.normalPrice, 19.99);
      expect(deal.savingsPercent, 75);
      expect(deal.metacriticScore, 86);
      expect(deal.releaseDate, 1706832000);
      expect(deal.savedAmount, closeTo(15.0, 0.001));
    });

    test('parses int and double prices without crashing', () {
      final deal = Deal.fromJson({
        ...stringJson,
        'salePrice': 5,
        'normalPrice': 20.0,
        'metacriticScore': 86,
        'releaseDate': 1706832000.0, // double where an int is expected
      });
      expect(deal.salePrice, 5.0);
      expect(deal.normalPrice, 20.0);
      expect(deal.metacriticScore, 86);
      expect(deal.releaseDate, 1706832000);
    });

    test('null values fall back to safe defaults', () {
      final deal = Deal.fromJson({
        ...stringJson,
        'salePrice': null,
        'steamRatingText': null,
        'steamAppID': null,
        'releaseDate': null,
      });
      expect(deal.salePrice, 0);
      expect(deal.steamRatingText, isNull);
      expect(deal.releaseDate, isNull);
      expect(deal.imageUrl, 'https://example.com/t.jpg');
    });

    test('missing fields never crash', () {
      final deal = Deal.fromJson(const {});
      expect(deal.title, 'Unknown game');
      expect(deal.dealID, '');
      expect(deal.salePrice, 0);
      expect(deal.metacriticScore, 0);
      expect(deal.releaseDate, isNull);
    });

    test('uses the Steam header image when a Steam app id exists', () {
      expect(Deal.fromJson(stringJson).imageUrl, contains('/steam/apps/12345/header.jpg'));
      expect(Deal.fromJson({...stringJson, 'steamAppID': '0'}).imageUrl, 'https://example.com/t.jpg');
    });

    test('toJson → fromJson round-trips (used by the offline cache)', () {
      final deal = Deal.fromJson(stringJson);
      expect(Deal.fromJson(deal.toJson()), deal);
    });

    test('Equatable: same data means equal, different data means not equal', () {
      expect(Deal.fromJson(stringJson), Deal.fromJson(Map.of(stringJson)));
      expect(Deal.fromJson(stringJson), isNot(Deal.fromJson({...stringJson, 'salePrice': '3.99'})));
      expect(Deal.fromJson(stringJson).copyWith(salePrice: 3.99).salePrice, 3.99);
    });
  });
}
