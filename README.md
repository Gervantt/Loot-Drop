# LootDrop

A Flutter app for Android that tracks PC game deals. It uses the free
[CheapShark API](https://apidocs.cheapshark.com) (no API key needed).
You can browse discounts, open a game to compare prices across stores, and save games to a
Watchlist that marks a game when its price drops.

Built with **BLoC + Repository** (layered architecture), Material 3, light and dark themes, and offline support.

## Screenshots

Release build running on an iPhone 15 with live CheapShark data.

| | Deals | Game detail | Watchlist (empty) | Settings |
|---|---|---|---|---|
| **Dark** | ![Deals, dark](docs/screenshots/iphone_deals_dark.jpg) | ![Game detail, dark](docs/screenshots/iphone_detail_dark.jpg) | ![Empty watchlist, dark](docs/screenshots/iphone_watchlist_empty_dark.jpg) | ![Settings, dark](docs/screenshots/iphone_settings_dark.jpg) |
| **Light** | ![Deals, light](docs/screenshots/iphone_deals_light.jpg) | ![Game detail, light](docs/screenshots/iphone_detail_light.jpg) | ![Empty watchlist, light](docs/screenshots/iphone_watchlist_empty_light.jpg) | ![Settings, light](docs/screenshots/iphone_settings_light.jpg) |

More states (iPhone simulator):

| Watchlist with a price drop | Search | Default store |
|---|---|---|
| ![Watchlist with a price drop](docs/screenshots/watchlist_dark.png) | ![Search results for "witcher"](docs/screenshots/search_light.png) | ![Default store filter dialog](docs/screenshots/store_filter_light.png) |
| A saved game that got cheaper shows "Price dropped"; the tab badge counts saved games | Debounced search combined with the store and price filters | The chosen store becomes the Deals filter on the next launch |

## Features → rubric

| Rubric item | Where |
|---|---|
| BLoC + Repository layers (UI → Bloc → Repository → Service) | `lib/blocs`, `lib/repositories`, `lib/services` |
| Full `Bloc` with events + sealed `Equatable` states | `lib/blocs/deals/` (`DealsBloc`) |
| Cubits | `GameDetailCubit`, `WatchlistCubit`, `ThemeCubit`, `StoresCubit`, `SettingsCubit` |
| Type-safe `fromJson` (string / int / null / missing) | `lib/core/utils/json_parse.dart`, `lib/models/` |
| Networking: 10 s timeout, try/catch → `ApiException` | `lib/services/cheapshark_api.dart` (`_getJson`) |
| Loading / list / error + Retry / empty / offline states | `lib/screens/deals_screen.dart`, `lib/widgets/` |
| 3+ connected screens with Navigator | Home shell (Deals, Watchlist, Settings) → Game detail (named routes) |
| Hero animation | `DealCard` ↔ `GameDetailScreen`, tag `deal-image-<gameID>` |
| `BlocBuilder` / `BlocSelector` / `context.watch` in build, `context.read` in callbacks | e.g. `home_shell.dart`, `deal_card.dart` |
| `BlocListener` for side effects | `watchlist_snackbar_listener.dart` ("Removed · Undo"), detail price sync |
| Pull to refresh, infinite scroll | `deals_screen.dart`, `DealsBloc` (`droppable()` for next page) |
| Swipe to remove + Undo | `watchlist_screen.dart` (`Dismissible`) |
| Local storage (`shared_preferences` + `jsonEncode`) | `lib/services/local_storage.dart` |
| Saved state is read before `runApp` | `lib/main.dart` |
| Offline cache of the last feed | `DealsRepository.readCachedDeals` + `OfflineBanner` |
| Responsive (320×640 → 412×915, 2 columns ≥ 600 dp, text ×1.3) | `LayoutBuilder` in `deals_screen.dart`, `test/widgets/responsive_test.dart` |
| **Bonus:** deep link `narxoz://store/product/{id}` | `lib/core/routing/deep_link_*.dart`, `AndroidManifest.xml` |
| **Bonus:** debounced real-time search | `debounceRestartable` in `deals_bloc.dart` |
| **Bonus:** `flutter_secure_storage` for the alert email | `lib/services/secure_storage.dart` |
| **Bonus:** launcher icon + native splash | `pubspec.yaml` (`flutter_launcher_icons`, `flutter_native_splash`) |
| Tests | `test/` — models, API (MockClient), blocTest, widgets, restart, responsive |

## Architecture

```
┌──────────────────────────── UI (screens/, widgets/) ────────────────────────────┐
│  BlocBuilder / BlocSelector / context.watch  ← build                            │
│  context.read<X>().add(Event) / .method()    ← callbacks (onTap, onRefresh…)    │
└──────────────┬───────────────────────────────────────────────▲──────────────────┘
               │ events / method calls                          │ emit(new State)
┌──────────────▼──────────────── blocs/ ───────────────────────┴──────────────────┐
│  DealsBloc · GameDetailCubit · WatchlistCubit · ThemeCubit · StoresCubit · …     │
└──────────────┬──────────────────────────────────────────────────────────────────┘
               │ Future<Model> / throws ApiException
┌──────────────▼──────────────── repositories/ ───────────────────────────────────┐
│  DealsRepository (API + offline cache) · WatchlistRepository · SettingsRepository│
└──────────────┬──────────────────────────────┬───────────────────────────────────┘
               │                              │
┌──────────────▼───────────┐   ┌──────────────▼────────────────────────────────────┐
│ CheapSharkApi (http)     │   │ LocalStorage (shared_preferences + JSON)          │
│ ImageLoader (image cache)│   │ SecureStorage (flutter_secure_storage, Keystore)  │
└──────────────────────────┘   └───────────────────────────────────────────────────┘
```

Rules: the UI never imports `http` or `shared_preferences`, and blocs never import Flutter widgets.
Every state is immutable (`final` fields, `copyWith`, new lists such as `[...old, ...page]`) and extends `Equatable`.

```
lib/
├── main.dart                 reads saved settings from disk, then runApp
├── app.dart                  MultiRepositoryProvider + MultiBlocProvider + MaterialApp
├── core/
│   ├── app_info.dart
│   ├── network/              api_exception.dart, api_urls.dart
│   ├── routing/              app_routes.dart, app_router.dart, deep_link_parser.dart, deep_link_listener.dart
│   ├── theme/                app_colors.dart, app_tokens.dart, app_typography.dart, loot_theme.dart, app_theme.dart
│   └── utils/                json_parse.dart, formatters.dart, validators.dart
├── models/                   deal, deal_filters, game_detail, store_price, store, watch_item
├── services/                 cheapshark_api, local_storage, secure_storage, image_loader
├── repositories/             deals_repository, watchlist_repository, settings_repository
├── blocs/
│   ├── deals/                deals_bloc, deals_event, deals_state
│   ├── game_detail/          game_detail_cubit, game_detail_state
│   ├── watchlist/            watchlist_cubit, watchlist_state
│   ├── theme/                theme_cubit
│   ├── stores/               stores_cubit, stores_state
│   └── settings/             settings_cubit, settings_state
├── screens/                  home_shell, deals_screen, game_detail_screen, watchlist_screen, settings_screen
└── widgets/                  deal_card, price_tag, error_view, empty_view, offline_banner, filter_chips,
                              skeleton_card, search_field, game_image, store_tile, watch_tile, …
```

The designs (screenshots, tokens, HTML sources) are in `design/`.

## API

Base URL: `https://www.cheapshark.com/api/1.0`

| Request | Used for |
|---|---|
| `GET /deals?pageNumber=&pageSize=30&sortBy=&storeID=&upperPrice=&title=` | Feed, search, filters, infinite scroll |
| `GET /games?id={gameID}` | Detail: info, `cheapestPriceEver`, store `deals[]` |
| `GET /games?ids=a,b,c` | Refresh Watchlist prices in a single request |
| `GET /stores` | Store names and logos (relative paths get the `https://www.cheapshark.com` prefix) |
| `https://www.cheapshark.com/redirect?dealID={dealID}` | The "Open" button (opens the store page in the browser) |
| `https://cdn.cloudflare.steamstatic.com/steam/apps/{steamAppID}/header.jpg` | Wide image; falls back to `thumb` |

CheapShark sends prices as strings (`"9.99"`) and sometimes sends `null`, so the models parse every field
with `toDoubleSafe` and similar helpers. The API also rejects generic User-Agents, so every request sends
`LootDrop/1.0 (…)`.

## How to run

Requirements: Flutter 3.27 or newer (built with 3.47), Android SDK, an emulator or a device.

```bash
flutter pub get
flutter run                    # on a running Android emulator
flutter analyze                # 0 issues
flutter test                   # all tests
```

To regenerate the icon and splash after changing `assets/icon/`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Deep link test

Open this command while the app is running or closed:

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/612"
```

It opens the Game detail screen for game `612`. Unknown links are ignored.

## Offline test

1. Start the app online so the first page of deals is saved.
2. Turn on airplane mode on the emulator and fully close the app.
3. Start the app again. The theme and Watchlist are restored. The feed shows the saved deals with the
   "Offline: showing saved deals" banner, and its Retry button reloads once you are back online.

## Credits

Data by [CheapShark](https://www.cheapshark.com). This app is not affiliated with CheapShark or any store.
