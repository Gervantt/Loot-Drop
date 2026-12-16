import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/models/deal.dart';
import 'package:lootdrop/models/deal_filters.dart';
import 'package:lootdrop/models/watch_item.dart';

void main() {
  final savedAt = DateTime.fromMillisecondsSinceEpoch(1700000000000);
  final item = WatchItem(
    gameID: '612',
    title: 'Ember Frontier',
    priceWhenSaved: 9.99,
    currentPrice: 4.99,
    savedAt: savedAt,
    bestStoreID: '1',
  );

  group('WatchItem', () {
    test('flags a price drop and its amount', () {
      expect(item.priceDropped, isTrue);
      expect(item.dropAmount, closeTo(5.0, 0.001));
      expect(item.copyWith(currentPrice: 9.99).priceDropped, isFalse);
    });

    test('toJson → fromJson round-trips', () {
      expect(WatchItem.fromJson(item.toJson()), item);
    });

    test('fromJson survives missing fields and string prices', () {
      final parsed = WatchItem.fromJson(const {'gameID': '1', 'priceWhenSaved': '2.99'});
      expect(parsed.title, 'Unknown game');
      expect(parsed.priceWhenSaved, 2.99);
      expect(parsed.currentPrice, 2.99); // no currentPrice saved → no change
      expect(parsed.priceDropped, isFalse);
    });

    test('fromDeal copies the sale price as the saved price', () {
      const deal = Deal(
        dealID: 'd',
        gameID: '7',
        title: 'Game',
        storeID: '1',
        salePrice: 3.5,
        normalPrice: 10,
        savings: 65,
      );
      final fromDeal = WatchItem.fromDeal(deal, now: savedAt);
      expect(fromDeal.priceWhenSaved, 3.5);
      expect(fromDeal.currentPrice, 3.5);
      expect(fromDeal.bestStoreID, '1');
    });
  });

  group('DealFilters', () {
    test('Equatable equality and isNarrowed', () {
      expect(const DealFilters(), const DealFilters());
      expect(const DealFilters().isNarrowed, isFalse);
      expect(const DealFilters(maxPrice: 5).isNarrowed, isTrue);
      expect(
        const DealFilters(storeId: '1').withQuery('halo'),
        const DealFilters(storeId: '1', query: 'halo'),
      );
    });
  });
}
