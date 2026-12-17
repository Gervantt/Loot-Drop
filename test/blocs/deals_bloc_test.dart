import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/deals/deals_bloc.dart';
import 'package:lootdrop/core/network/api_exception.dart';
import 'package:lootdrop/models/deal.dart';
import 'package:lootdrop/models/deal_filters.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fakes.dart';

class MockDealsRepository extends Mock implements DealsRepository {}

void main() {
  const filters = DealFilters();
  final now = DateTime(2026, 12, 16, 18, 0);
  final savedAt = DateTime(2026, 12, 15, 14, 32);
  final page0 = fakeDeals(30);
  final page1 = fakeDeals(30, start: 31);
  const offline = ApiException('No internet connection.');
  late MockDealsRepository repository;

  setUpAll(() => registerFallbackValue(const DealFilters()));

  setUp(() {
    repository = MockDealsRepository();
    when(() => repository.pageSize).thenReturn(30);
    when(() => repository.readCachedDeals()).thenReturn(null);
  });

  DealsBloc build() => DealsBloc(repository, clock: () => now);

  group('DealsBloc first page', () {
    blocTest<DealsBloc, DealsState>(
      'started → [Loading, Loaded]',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page0),
      build: build,
      act: (bloc) => bloc.add(const DealsStarted()),
      expect: () => [
        const DealsLoading(filters: filters),
        DealsLoaded(filters: filters, deals: page0, hasMore: true, updatedAt: now),
      ],
    );

    blocTest<DealsBloc, DealsState>(
      'failure without cache → [Loading, Error]',
      setUp: () => when(() => repository.fetchDeals(any())).thenThrow(offline),
      build: build,
      act: (bloc) => bloc.add(const DealsStarted()),
      expect: () => [
        const DealsLoading(filters: filters),
        DealsError(filters: filters, message: offline.message),
      ],
    );

    blocTest<DealsBloc, DealsState>(
      'failure with cache → [Loading, Loaded(isOffline: true)]',
      setUp: () {
        when(() => repository.fetchDeals(any())).thenThrow(offline);
        when(() => repository.readCachedDeals()).thenReturn(CachedDeals(deals: page0, savedAt: savedAt));
      },
      build: build,
      act: (bloc) => bloc.add(const DealsStarted()),
      expect: () => [
        const DealsLoading(filters: filters),
        DealsLoaded(filters: filters, deals: page0, hasMore: false, isOffline: true, updatedAt: savedAt),
      ],
    );

    blocTest<DealsBloc, DealsState>(
      'retry after an error → [Loading, Loaded]',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page0),
      build: build,
      seed: () => DealsError(filters: filters, message: offline.message),
      act: (bloc) => bloc.add(const DealsRetryPressed()),
      expect: () => [
        const DealsLoading(filters: filters),
        DealsLoaded(filters: filters, deals: page0, hasMore: true, updatedAt: now),
      ],
    );

    blocTest<DealsBloc, DealsState>(
      'empty response → [Loading, Empty]',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => const []),
      build: build,
      act: (bloc) => bloc.add(const DealsStarted()),
      expect: () => [const DealsLoading(filters: filters), const DealsEmpty(filters: filters)],
    );

    blocTest<DealsBloc, DealsState>(
      'refresh keeps the list visible (no Loading) and completes its completer',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page1),
      build: build,
      seed: () => DealsLoaded(filters: filters, deals: page0, hasMore: true, updatedAt: savedAt),
      act: (bloc) async {
        final event = DealsRefreshed();
        bloc.add(event);
        await event.completer.future;
      },
      expect: () => [DealsLoaded(filters: filters, deals: page1, hasMore: true, updatedAt: now)],
    );
  });

  group('DealsBloc next page', () {
    final loaded = DealsLoaded(filters: filters, deals: page0, hasMore: true, updatedAt: now);

    blocTest<DealsBloc, DealsState>(
      'appends a new list and skips games already shown',
      setUp: () =>
          when(() => repository.fetchDeals(any(), page: 1))
              .thenAnswer((_) async => [page0.first, ...page1.take(9)]),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const DealsNextPageRequested()),
      expect: () => [
        loaded.copyWith(isLoadingMore: true),
        loaded.copyWith(deals: [...page0, ...page1.take(9)], page: 1, hasMore: false),
      ],
      verify: (_) => expect(page0, hasLength(30), reason: 'old list must not be mutated'),
    );

    blocTest<DealsBloc, DealsState>(
      'failure keeps the loaded deals and marks loadMoreFailed',
      setUp: () => when(() => repository.fetchDeals(any(), page: 1)).thenThrow(offline),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const DealsNextPageRequested()),
      expect: () => [loaded.copyWith(isLoadingMore: true), loaded.copyWith(loadMoreFailed: true)],
    );

    blocTest<DealsBloc, DealsState>(
      'does nothing when offline or when there are no more pages',
      build: build,
      seed: () =>
          DealsLoaded(filters: filters, deals: page0, hasMore: false, isOffline: true, updatedAt: now),
      act: (bloc) => bloc.add(const DealsNextPageRequested()),
      expect: () => const <DealsState>[],
      verify: (_) => verifyNever(() => repository.fetchDeals(any(), page: any(named: 'page'))),
    );
  });

  group('DealsBloc search and filters', () {
    const halo = DealFilters(query: 'halo');

    blocTest<DealsBloc, DealsState>(
      'query debounce: fast typing emits once and sends ONE request',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page0),
      build: build,
      act: (bloc) => bloc
        ..add(const DealsQueryChanged('h'))
        ..add(const DealsQueryChanged('ha'))
        ..add(const DealsQueryChanged('hal'))
        ..add(const DealsQueryChanged('halo ')), // trimmed
      wait: const Duration(milliseconds: 500), // > 400 ms debounce
      expect: () => [
        const DealsLoading(filters: halo),
        DealsLoaded(filters: halo, deals: page0, hasMore: true, updatedAt: now),
      ],
      verify: (_) {
        verify(() => repository.fetchDeals(halo)).called(1);
        verifyNever(() => repository.fetchDeals(const DealFilters(query: 'h')));
        verifyNever(() => repository.fetchDeals(const DealFilters(query: 'hal')));
      },
    );

    blocTest<DealsBloc, DealsState>(
      'restartable: a newer query cancels the slower older one',
      setUp: () {
        final slow = Completer<List<Deal>>();
        when(() => repository.fetchDeals(const DealFilters(query: 'ha'))).thenAnswer((_) => slow.future);
        when(() => repository.fetchDeals(halo)).thenAnswer((_) async {
          slow.complete(page1); // the old answer arrives late…
          return page0;
        });
      },
      build: build,
      act: (bloc) async {
        bloc.add(const DealsQueryChanged('ha'));
        await Future<void>.delayed(const Duration(milliseconds: 450));
        bloc.add(const DealsQueryChanged('halo'));
      },
      wait: const Duration(milliseconds: 500),
      // …but is never emitted: only "halo" results reach the UI.
      expect: () => [
        const DealsLoading(filters: DealFilters(query: 'ha')),
        const DealsLoading(filters: halo),
        DealsLoaded(filters: halo, deals: page0, hasMore: true, updatedAt: now),
      ],
    );

    blocTest<DealsBloc, DealsState>(
      'filter change keeps the query and reloads with the new filters',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page0),
      build: build,
      seed: () => DealsLoaded(filters: halo, deals: page0, hasMore: true, updatedAt: now),
      act: (bloc) => bloc.add(const DealsFilterChanged(storeId: '1', maxPrice: 5, sort: DealSort.newest)),
      expect: () {
        const next = DealFilters(storeId: '1', maxPrice: 5, sort: DealSort.newest, query: 'halo');
        return [
          const DealsLoading(filters: next),
          DealsLoaded(filters: next, deals: page0, hasMore: true, updatedAt: now),
        ];
      },
    );

    blocTest<DealsBloc, DealsState>(
      'reset clears store, price and query but keeps the sort',
      setUp: () => when(() => repository.fetchDeals(any())).thenAnswer((_) async => page0),
      build: build,
      seed: () => const DealsEmpty(
        filters: DealFilters(storeId: '1', maxPrice: 5, sort: DealSort.lowestPrice, query: 'zzz'),
      ),
      act: (bloc) => bloc.add(const DealsFiltersReset()),
      expect: () => [
        const DealsLoading(filters: DealFilters(sort: DealSort.lowestPrice)),
        DealsLoaded(
          filters: const DealFilters(sort: DealSort.lowestPrice),
          deals: page0,
          hasMore: true,
          updatedAt: now,
        ),
      ],
    );
  });
}
