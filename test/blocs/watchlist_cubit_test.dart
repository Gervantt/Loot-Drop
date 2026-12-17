import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/watchlist/watchlist_cubit.dart';
import 'package:lootdrop/core/network/api_exception.dart';
import 'package:lootdrop/models/game_detail.dart';
import 'package:lootdrop/models/store_price.dart';
import 'package:lootdrop/models/watch_item.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
import 'package:lootdrop/repositories/watchlist_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchlistRepository extends Mock implements WatchlistRepository {}

class MockDealsRepository extends Mock implements DealsRepository {}

void main() {
  final savedAt = DateTime(2026, 12, 17, 10, 0);
  WatchItem item(String id, {double saved = 9.99, double current = 9.99}) => WatchItem(
    gameID: id,
    title: 'Game $id',
    priceWhenSaved: saved,
    currentPrice: current,
    savedAt: savedAt,
  );

  final a = item('1');
  final b = item('2');
  late MockWatchlistRepository repository;
  late MockDealsRepository deals;

  setUp(() {
    repository = MockWatchlistRepository();
    deals = MockDealsRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
  });

  WatchlistCubit build([List<WatchItem> items = const []]) =>
      WatchlistCubit(repository, deals, initialItems: items);

  blocTest<WatchlistCubit, WatchlistState>(
    'add puts the game first and persists the new list',
    build: () => build([a]),
    act: (cubit) => cubit.add(b),
    expect: () => [
      WatchlistState(items: [b, a], lastChange: WatchlistChange(WatchlistAction.added, b, 0)),
    ],
    verify: (cubit) {
      expect(cubit.state.count, 2);
      verify(() => repository.save([b, a])).called(1);
    },
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'adding a game that is already saved does nothing',
    build: () => build([a]),
    act: (cubit) => cubit.add(a),
    expect: () => const <WatchlistState>[],
    verify: (_) => verifyNever(() => repository.save(any())),
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'remove persists, undo puts the game back in the same place',
    build: () => build([a, b]),
    act: (cubit) async {
      await cubit.remove('1');
      await cubit.undo();
    },
    expect: () => [
      WatchlistState(items: [b], lastChange: WatchlistChange(WatchlistAction.removed, a, 0)),
      WatchlistState(items: [a, b]),
    ],
    verify: (_) {
      verify(() => repository.save([b])).called(1);
      verify(() => repository.save([a, b])).called(1);
    },
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'toggle adds then removes',
    build: build,
    act: (cubit) async {
      await cubit.toggle(a);
      await cubit.toggle(a);
    },
    verify: (cubit) {
      expect(cubit.state.items, isEmpty);
      verify(() => repository.save(any())).called(2);
    },
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'refreshPrices marks a price drop',
    setUp: () => when(() => deals.fetchGames(['1'])).thenAnswer(
      (_) async => {
        '1': const GameDetail(
          gameID: '1',
          title: 'Game 1',
          thumb: '',
          cheapestPriceEver: 2,
          deals: [StorePrice(storeID: '7', dealID: 'x', price: 4.99, retailPrice: 19.99, savings: 75)],
        ),
      },
    ),
    build: () => build([a]),
    act: (cubit) => cubit.refreshPrices(),
    verify: (cubit) {
      final refreshed = cubit.state.items.single;
      expect(refreshed.priceDropped, isTrue);
      expect(refreshed.dropAmount, closeTo(5.0, 0.001));
      expect(refreshed.bestStoreID, '7');
      expect(cubit.state.droppedCount, 1);
    },
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'refreshPrices offline keeps the saved prices',
    setUp: () => when(() => deals.fetchGames(any())).thenThrow(const ApiException('offline')),
    build: () => build([a]),
    act: (cubit) => cubit.refreshPrices(),
    expect: () => const <WatchlistState>[],
  );
}
