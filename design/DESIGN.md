# LootDrop — design handoff

Android game-deal tracker (Flutter, Material 3). Data from the CheapShark API.
Users browse PC game deals, open a game to compare store prices, and save games to a Watchlist.
Both **dark and light** themes; must work from **320×640** up to **412×915**.

## What's in this folder

| Path | What it is |
|---|---|
| `screenshots/` | The approved design. Each PNG shows the **dark** phone (left) and **light** phone (right) for one screen/state, at 1:1 scale (1 px = 1 dp). **Match these.** |
| `design-source/*.html` | The source of the mockups. All sizes, paddings, radii, font sizes and colors are written inline as CSS — read them when a value isn't in this doc. Ignore the templating (`<sc-for>`, `<sc-if>`, `{{ }}`, `class Component extends DCLogic`); `var(--pr)` etc. map to the tokens below. |
| `tokens/design-tokens.json` | All colors (dark + light), type scale, spacing, radii, sizes. Single source of truth. |
| `flutter/lib/theme/app_theme.dart` | Ready `ThemeData` for both themes + `LootTheme` extension (loot tag color, image scrim, price text styles) + `AppSpace` / `AppRadius` / `AppSizes`. Copy to `lib/theme/`. |
| `assets/icon/` | App icon (SVG + PNG): full-bleed 1024, rounded, adaptive foreground/monochrome 432, splash logo 1152. |

Screenshot index:

| File | Screen |
|---|---|
| `00_brand_icon_splash.png` | App icon at all sizes, splash (dark/light) |
| `01_spec.png` | Visual spec board (tokens, contrast, type, spacing, radii) |
| `10_deals_success.png` | Deals feed — list |
| `11_deals_pull_to_refresh.png` | Deals — pull-to-refresh indicator |
| `12_deals_loading.png` | Deals — skeleton loading |
| `13_deals_error_no_connection.png` | Deals — error, no connection, Retry |
| `14_deals_empty_search.png` | Deals — search with no results |
| `15_deals_offline_banner.png` | Deals — offline, showing cached deals |
| `20_detail.png` / `21_detail_in_watchlist.png` | Game detail, FAB not saved / saved |
| `30_watchlist_swipe.png` / `31_watchlist_empty.png` | Watchlist with swipe-to-remove / empty |
| `40_settings.png` | Settings |
| `50–53_*_320.png` | Deals, Detail, Watchlist, Settings at 320×640 |
| `60–63_*_412.png` | Deals, Detail, Watchlist, Settings at 412×915 |

## Global rules (acceptance criteria)

1. **No overflow at 320 dp width**, and at text scale 1.3. Never give a fixed height to anything that holds text. Titles use `maxLines` + `TextOverflow.ellipsis`; meta rows and price rows are `Wrap`s.
2. **Touch targets ≥ 48 dp** everywhere (icon buttons 48×48, Open buttons 48 high, chips 36 visual with `MaterialTapTargetSize.padded`, nav items full 80 high).
3. **Both themes** from `AppTheme.dark` / `AppTheme.light`. No hard-coded colors in widgets except the ones in `LootTheme`.
4. Horizontal screen margin: **16 dp**, or **12 dp when width < 360** (`AppSpace.screenMargin(context)`). From 600 dp wide the deal list may become a 2-column grid.
5. Thumbnails always `AspectRatio(460 / 215)` + `BoxFit.cover`, with a placeholder color while loading (`surfaceContainer`).
6. Icons: Material Symbols **outlined**, 22–24 dp (`Icons.search`, `Icons.close`, `Icons.sell_outlined`, `Icons.favorite_border` / `Icons.favorite`, `Icons.tune`, `Icons.thumb_up_outlined`, `Icons.wifi_off`, `Icons.refresh`, `Icons.arrow_back`, `Icons.open_in_new`, `Icons.check`, `Icons.delete_outline`, `Icons.arrow_downward`, `Icons.local_fire_department_outlined`, `Icons.dark_mode_outlined`, `Icons.info_outline`, `Icons.sort`, `Icons.expand_more`, `Icons.chevron_right`, `Icons.search_off`).
7. Respect reduced motion (`MediaQuery.disableAnimationsOf(context)`): no shimmer animation, instant transitions.

## App structure

`Scaffold` + `NavigationBar` with 3 destinations: **Deals** (`sell`), **Watchlist** (`favorite`), **Settings** (`tune`). Keep each tab's state (e.g. `IndexedStack` or a shell route).
The Watchlist destination icon has a `Badge(label: Text('$count'))`, **hidden when count is 0**. Selected icon on Watchlist is the filled heart.
Game detail is a pushed full-screen route (no nav bar).

## 1. Deals feed (tab 1)

Top to bottom (see `10_deals_success.png`, source `design-source/Deals.html`):

- **Title row**, 48 high, top padding 8: icon (28 dp, rounded app icon) + "LootDrop" in `titleLarge` (Space Grotesk 22/28 bold).
- **Search field**, 8 below: height 52, fully rounded, fill `surfaceContainer`, leading search icon, hint "Search games", trailing clear (×) 48×48 button **only when text is not empty**. Live search: debounce ~350 ms, cancel the previous request.
- **Chip row 1 — stores**, 12 below: horizontally scrollable `FilterChip`s, 36 high, radius 10, gap 8: **All** (selected by default), Steam, GOG, Epic, Humble, Fanatical… (build from the stores endpoint). Selected = `primaryContainer` fill + check icon; unselected = transparent + 1 dp `outline` border.
- **Chip row 2**, 12 below: a **sort** menu chip first (fill `surfaceContainerHigh`, sort icon + label + ▾; options *Best deal / Biggest % / Lowest price / Newest*), then price chips **Under $5 / Under $10 / Under $15** (single-select, tap again to clear).
- **List**, 16 below, gap 16, bottom padding so the last card clears the nav bar. `RefreshIndicator` around it.

### Deal card
`Card` (fill `surfaceContainerLow`, radius 20, 1 dp `outlineVariant` border, clip):
- **Thumbnail** 460:215, full width. Wrap it in `Hero(tag: 'deal-thumb-<dealID>')`.
  - **Loot tag**, top-left at 12/12: "−75%" (use a real minus “−”), Space Grotesk 16/20 bold, padding 4×10, fill `LootTheme.lootTag` (#FFB13D in both themes), text `onLootTag`, radius `AppRadius.lootTag`, small shadow.
  - **Heart button**, top-right at 6/6: 48×48 circle, fill `imageScrim` (#14110F at 55%). Outline white heart when not saved; filled amber (#FFB13D) heart when saved. Toggles Watchlist.
- **Body**, padding 12 top / 16 sides / 16 bottom, gap 8:
  - Title — `titleMedium` (Inter 16/22 w600), **maxLines 2, ellipsis**.
  - Meta `Wrap` (spacing 12, runSpacing 6), Inter 12/16 w500 `onSurfaceVariant`: [20 dp store tile (radius 6, `surfaceContainerHigh`, store icon or first letter) + store name] · [thumb-up 14 + `steamRatingText`] · [**MC chip** only if Metacritic score > 0: "MC 86", 11/14 bold, 1 dp `outline` border, radius 6].
  - Price row (`Wrap`, baseline): **sale price** `LootTheme.priceLarge` (24/28) · **normal price** struck through, Inter 14 `onSurfaceVariant` · right-aligned "Save $15.00" Inter 12 w600 `primary`.
- Tapping the card/title opens Game detail.

### States (one sealed state class)
| State | When | Look |
|---|---|---|
| Loading | first load, nothing cached | header + chips stay; 2–3 **skeleton cards**: image block `surfaceContainer`, text bars `surfaceContainerHigh` (82%, 54%, 40% width; price bar 72 dp). Shimmer 1.2 s, static if reduced motion. (`12_deals_loading.png`) |
| Success | data | list (`10_deals_success.png`) |
| Refreshing | pull-to-refresh | `RefreshIndicator` (color `primary`, background `surfaceContainerHigh`) (`11_…`) |
| Error | request failed **and nothing cached** | centered below chips: 96 dp circle `errorContainer` with wifi-off icon 44 `onErrorContainer`; "No connection" `titleLarge`; message "We couldn’t reach CheapShark. Check Wi‑Fi or mobile data and try again." `bodyMedium onSurfaceVariant`, max width 280; **Retry** `FilledButton.icon` 56 high, min width 200, refresh icon. (`13_…`) |
| Empty | search/filters return nothing | 96 dp circle `surfaceContainer` with search-off icon; "No deals found"; “Nothing matches “<query>” under $5. Try a shorter name or loosen the filters.”; `OutlinedButton` "Clear search & filters" (48 high). (`14_…`) |
| Offline | request failed **but cache exists** | cached list + banner under chips: radius 16, fill `surfaceContainerHigh`, wifi-off icon, "Offline: showing saved deals" (14 w600) / "Last updated today, 14:32" (12 `onSurfaceVariant`), trailing `TextButton` "Retry". (`15_…`) |

## 2. Game detail (pushed)
(`20_detail.png`, `21_detail_in_watchlist.png`, source `design-source/Detail.html`)
- **Header image** full width, 460:215, `Hero` with the same tag as the card. Back button overlaid top-left at 8/8: 48 circle, `imageScrim` fill, white arrow.
- Content padding 16 (12 compact), gap 16, bottom padding 112 (FAB clearance):
  - Title `titleLarge`, maxLines 3. Below: thumb-up + "Very Positive on Steam" (13/18 `onSurfaceVariant`) + MC chip.
  - **Cheapest-ever block**: radius 16, fill `primaryContainer`, text `onPrimaryContainer`, padding 14×16. Leading 40 dp circle (`primary` fill, flame icon `onPrimary`). Lines: "Cheapest ever" (12 w600) / "$3.99 on 14 Mar 2025" (Space Grotesk 17/22 bold) / "Today’s best is $1.00 above the record" (12).
  - Header row: "Prices in stores" (16/22 w600) + right "5 stores" (12 `onSurfaceVariant`).
  - **Store list** in a card (radius 20, `outlineVariant` border), rows separated by 1 dp dividers, sorted by price ascending. Row: padding 12 / 8 right / 14 left, gap 12:
    - 40 dp store logo tile (radius 12, `surfaceContainerHigh`).
    - Column: store name (14/20 w600, 1 line ellipsis) + "Best" label (11 bold `primary`) on the cheapest row; then `Wrap`: price `priceSmall` (16/20) · retail struck (12) · savings badge "−75%" (11 bold, `primaryContainer`/`onPrimaryContainer`, radius 6). At 320 dp the badge wraps to a 2nd line — that's expected.
    - **Open** `OutlinedButton` 48 high: "Open" + open_in_new 16. Opens the CheapShark redirect URL in the browser (`url_launcher`).
- **FAB** `FloatingActionButton.extended`, bottom 24, right = screen margin, 56 high, radius 16:
  - Not saved: `primary` / `onPrimary`, heart-outline icon, "Add to Watchlist".
  - Saved: `primaryContainer` / `onPrimaryContainer`, check icon, "In Watchlist". Tap toggles; show SnackBar with Undo.

## 3. Watchlist (tab 2)
(`30_watchlist_swipe.png`, `31_watchlist_empty.png`, source `design-source/Watchlist.html`)
- Header (min 64 high): "Watchlist" `headlineSmall` + subtitle "3 games · 2 cheaper than when saved" (12 `onSurfaceVariant`); trailing sort `IconButton`.
- Hint line "Swipe left on a game to remove it" (12 `onSurfaceVariant`), then list gap 12.
- **Row** (`Dismissible`, `endToStart`): card radius 20, `surfaceContainerLow`, 1 dp `outlineVariant`, padding 12, gap 12:
  - Thumbnail 104 dp wide (**88 when width < 360**), 460:215, radius 10.
  - Title 14/20 w600 maxLines 2 · price `priceMedium` (18/24) + "best at Steam" (12) · then either
    - **"Price dropped −$5.00"** chip (arrow-down 14 + text 12 bold; `primaryContainer`/`onPrimaryContainer`, radius 8) and the price colored `primary` — when current best < price when saved; or
    - "Saved at $2.99 · no change" (12 `onSurfaceVariant`).
  - **Swipe background**: `errorContainer`, right-aligned 104 dp area with trash icon 24 + "Remove" (12 w600 `onErrorContainer`). On dismiss: remove + SnackBar "Removed · Undo".
- **Empty state**: 96 dp circle `surfaceContainer` with heart icon in `primary`; "Nothing saved yet" `titleLarge`; "Tap ♡ on a deal. We’ll keep its price here and flag it when it drops." (inline heart icon); `FilledButton` "Browse deals" → switches to Deals tab. Nav badge hidden.

## 4. Settings (tab 3)
(`40_settings.png`, source `design-source/Settings.html`)
Header "Settings" `headlineSmall`. Sections with headers (14/20 w600 `primary`, padding 12 top 4 bottom):
- **Appearance** — `SwitchListTile` "Dark mode", subtitle On/Off, moon icon. (Persist; optionally a 3-way System/Light/Dark.)
- **Deals** — `ListTile` "Default store filter", subtitle "All stores", chevron → picker. Used as the initial store chip.
- **Storage** — `ListTile` "Clear cached data", subtitle "12.4 MB of saved deals and images. Your Watchlist is kept." (real size), trash icon → confirm dialog.
- **About** — "App version" / "1.0.0 (build 12)" (from `package_info_plus`); "Data by CheapShark" / "Prices and deals via the CheapShark API" + open_in_new → https://www.cheapshark.com.
Tiles min height 72 (56 for one-line), icon 24 `onSurfaceVariant`, gap 16.

## 5. App icon & splash
- `flutter_launcher_icons`: `image_path: assets/icon/app_icon_fullbleed.png`, `adaptive_icon_background: "#FFB13D"`, `adaptive_icon_foreground: assets/icon/adaptive_foreground.png`, `adaptive_icon_monochrome: assets/icon/adaptive_monochrome.png`.
- `flutter_native_splash`: `color: "#FAF6F1"`, `color_dark: "#14110F"`, `image: assets/icon/splash_logo.png`, and the same under `android_12:` (`image`, `color`, `color_dark`). Android 12+ shows the icon only; the first Flutter frame (or a short in-app splash) shows icon 96 + "LootDrop" (`displaySmall`) + "Game deals, dropped." (14 `onSurfaceVariant`) centered, "Data by CheapShark" (12) 40 dp from the bottom — see `00_brand_icon_splash.png`.

## 6. Data (CheapShark) — verify details at https://apidocs.cheapshark.com
Base: `https://www.cheapshark.com/api/1.0`
- Deals list: `GET /deals?storeID=&upperPrice=&sortBy=&title=&pageSize=&pageNumber=`.
  Sort mapping: Best deal → `Deal Rating`, Biggest % → `Savings`, Lowest price → `Price`, Newest → `Recent`.
  Card fields: `title`, `dealID`, `gameID`, `storeID`, `salePrice`, `normalPrice`, `savings` (round → “−75%”), `steamRatingText` (may be null → hide), `metacriticScore` ("0" → hide MC chip), `thumb`, `steamAppID`.
- Game detail: `GET /games?id=<gameID>` → `info`, `cheapestPriceEver { price, date (unix seconds) }`, `deals[] { storeID, dealID, price, retailPrice, savings }`.
- Stores: `GET /stores` → `storeID`, `storeName`, `isActive`, `images { logo, icon, banner }` (relative paths, prefix `https://www.cheapshark.com`). Cache it; use for store names, chips and logos; fall back to a letter tile.
- Open in store: `https://www.cheapshark.com/redirect?dealID=<dealID>`.
- Wide images: CheapShark `thumb` is small. When `steamAppID` is present, use the Steam header image (460×215) for that app id; otherwise `thumb` with `BoxFit.cover`.
- Cache last successful deals list (for Offline state) and images (`cached_network_image`). Watchlist persisted locally: `gameID`, `title`, `thumb`/`steamAppID`, `priceWhenSaved`, `savedAt`; refresh current best price on open.
- Be gentle with the API (debounce, no polling loops).

## 7. Motion
- Card → detail: Hero on the image (same 460:215 ratio, card radius 20 → 0).
- FAB label change: `AnimatedSwitcher` 200 ms.
- Skeleton shimmer `surfaceContainer` → `surfaceContainerHigh`, 1.2 s loop.
- All off when reduced motion is on.
