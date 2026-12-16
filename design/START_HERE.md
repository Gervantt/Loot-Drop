# LootDrop: как отдать дизайн в Claude Code

1. Положи эту папку в корень Flutter-проекта как `design/` (или рядом с проектом).
2. Открой Claude Code в корне проекта и вставь промпт ниже.

---

## Промпт для Claude Code

```
В папке design/ лежит утверждённый дизайн Android-приложения LootDrop (Flutter, Material 3, данные из CheapShark API).

Сначала прочитай design/DESIGN.md полностью и посмотри все картинки в design/screenshots/
(на каждой слева тёмная тема, справа светлая, масштаб 1:1, 1 px = 1 dp).
Точные отступы, размеры и цвета бери из design/tokens/design-tokens.json и design/design-source/*.html.

Задача: реализовать приложение по этому дизайну.
- Скопируй design/flutter/lib/theme/app_theme.dart в lib/theme/ и используй AppTheme.dark / AppTheme.light.
  Не хардкодь цвета в виджетах: только Theme.of(context).colorScheme и LootTheme.of(context).
- 3 вкладки в NavigationBar: Deals, Watchlist (бейдж с количеством, скрыт при 0), Settings.
  Game detail открывается поверх (push) с Hero-анимацией картинки.
- Все состояния ленты Deals: loading (скелетоны), success, pull-to-refresh, error (No connection + Retry),
  empty search, offline (кэш + баннер). Одно sealed-состояние.
- Watchlist: swipe-to-remove с красным фоном, пометка "Price dropped", пустое состояние.
- Settings: переключатель тёмной темы, магазин по умолчанию, очистка кэша, About.
- Иконка и сплэш: из design/assets/icon через flutter_launcher_icons и flutter_native_splash (настройки в DESIGN.md §5).

Обязательные требования:
- Нет переполнения текста на ширине 320 dp и при масштабе текста 1.3 (maxLines + ellipsis, Wrap, без фиксированной высоты у текста).
- Все нажимаемые элементы не меньше 48×48 dp.
- Обе темы выглядят как на скриншотах.

Работай по шагам: сначала покажи план (структура папок, пакеты, модели, слой данных), потом делай экран за экраном.
После каждого экрана запусти flutter analyze и сверь результат со скриншотом.
В конце добавь widget-тесты, которые рендерят каждый экран на 320×640, 360×800 и 412×915 в обеих темах
и проверяют, что нет overflow.
Эндпоинты CheapShark сверь с https://apidocs.cheapshark.com перед тем, как писать слой данных.
```

---

## Что внутри

- `DESIGN.md`: полная спецификация каждого экрана и состояния, правила, данные, анимации (на английском, для Claude Code).
- `screenshots/`: 21 картинка всех экранов и состояний, тёмная и светлая тема.
- `tokens/design-tokens.json`: цвета, шрифты, отступы, радиусы.
- `flutter/lib/theme/app_theme.dart`: готовая тема (Flutter 3.27+).
- `design-source/`: исходники макетов (HTML с точными значениями).
- `assets/icon/`: иконка приложения и логотип для сплэша (PNG + SVG).

Живой макет: https://claude.ai/artifact/APMFAdXw5qKEZ615zv2uYo
