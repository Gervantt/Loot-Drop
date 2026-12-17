import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/models/watch_item.dart';
import 'package:lootdrop/repositories/watchlist_repository.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<WatchlistRepository> repositoryWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return WatchlistRepository(LocalStorage(await SharedPreferences.getInstance()));
  }

  test('save → load returns the same items', () async {
    final repository = await repositoryWith({});
    final items = [
      WatchItem(
        gameID: '612',
        title: 'Ember Frontier',
        priceWhenSaved: 9.99,
        currentPrice: 4.99,
        savedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
      ),
    ];

    await repository.save(items);

    expect(repository.load(), items);
  });

  test('corrupted JSON gives an empty list instead of a crash', () async {
    final repository = await repositoryWith({StorageKeys.watchlist: '[{"gameID": "1", broken'});
    expect(repository.load(), isEmpty);
  });

  test('wrong JSON shape and junk entries are ignored', () async {
    expect((await repositoryWith({StorageKeys.watchlist: '{"not":"a list"}'})).load(), isEmpty);
    final mixed = await repositoryWith({StorageKeys.watchlist: '[1, "x", {"gameID":"5","title":"Ok"}]'});
    expect(mixed.load().single.gameID, '5');
  });
}
