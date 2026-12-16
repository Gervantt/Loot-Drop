import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lootdrop/core/network/api_exception.dart';
import 'package:lootdrop/models/deal_filters.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
import 'package:lootdrop/services/cheapshark_api.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  final savedAt = DateTime(2026, 12, 16, 14, 32);
  late bool online;
  late LocalStorage storage;

  DealsRepository buildRepository() {
    final api = CheapSharkApi(
      MockClient((request) async {
        if (!online) throw const SocketException('offline');
        if (request.url.path.endsWith('/stores')) {
          return http.Response('[{"storeID":"1","storeName":"Steam","isActive":1}]', 200);
        }
        return http.Response(jsonEncode(fakeDeals(2).map((d) => d.toJson()).toList()), 200);
      }),
    );
    return DealsRepository(api: api, storage: storage, images: const FakeImageLoader(), clock: () => savedAt);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    online = true;
  });

  test('a successful first page is cached and can be read back', () async {
    final repository = buildRepository();
    expect(repository.readCachedDeals(), isNull);

    final deals = await repository.fetchDeals(const DealFilters());

    expect(repository.readCachedDeals(), CachedDeals(deals: deals, savedAt: savedAt));
    expect(repository.cacheSizeBytes, greaterThan(0));
  });

  test('later pages do not overwrite the cache', () async {
    final repository = buildRepository();
    await repository.fetchDeals(const DealFilters(), page: 3);
    expect(repository.readCachedDeals(), isNull);
  });

  test('network failure throws ApiException and keeps the cache', () async {
    final repository = buildRepository();
    await repository.fetchDeals(const DealFilters());
    online = false;

    await expectLater(repository.fetchDeals(const DealFilters()), throwsA(isA<ApiException>()));
    expect(repository.readCachedDeals()?.deals, hasLength(2));
  });

  test('corrupted cache JSON reads as null instead of crashing', () async {
    await storage.setString(StorageKeys.dealsCache, '{not json');
    expect(buildRepository().readCachedDeals(), isNull);
  });

  test('stores fall back to the saved copy when offline', () async {
    final repository = buildRepository();
    await repository.fetchStores();
    online = false;
    expect((await repository.fetchStores()).single.storeName, 'Steam');
  });

  test('clearCache removes deals, stores and images', () async {
    final repository = buildRepository();
    await repository.fetchDeals(const DealFilters());
    await repository.fetchStores();
    final clearsBefore = FakeImageLoader.clearCalls;

    await repository.clearCache();

    expect(repository.readCachedDeals(), isNull);
    expect(repository.cacheSizeBytes, 0);
    expect(FakeImageLoader.clearCalls, clearsBefore + 1);
  });
}
