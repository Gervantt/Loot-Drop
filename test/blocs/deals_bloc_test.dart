import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/deals/deals_bloc.dart';
import 'package:lootdrop/core/network/api_exception.dart';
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
}
