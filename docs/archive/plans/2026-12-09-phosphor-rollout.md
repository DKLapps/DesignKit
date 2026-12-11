---
status: done
kind: plan
created: 2026-12-09
updated: 2026-12-11
approved: 2026-12-09
tasks: [2026-12-09-phosphor-designkit, 2026-12-09-phosphor-size, 2026-12-09-phosphor-picker, 2026-12-11-phosphor-default, 2026-12-11-phosphor-leftovers]
---
# Phosphor в DesignKit и в приложениях: план работ

> **Для агента:** выполнять по задачам, отмечая шаги (`- [ ]`). Код Swift в Linux-контейнере
> не собирается: компилятор и тесты на iOS — CI (запушил — прочитай логи), Python-шаги
> проверяются здесь.

**Цель:** DesignKit рисует каждый символ, который ему передают по имени Apple, иконкой Phosphor,
когда приложение включило набор; Platina, Dalada и Tenra включают его и переводят свои прямые
вызовы символов на API DesignKit.

**Устройство:** имя символа Apple остаётся идентификатором везде (код, CoreData, CSV,
`IconSource.sfSymbol`). Таблица `Icons/phosphor/symbols.json` сопоставляет имени Apple иконку
Phosphor; `scripts/build_symbols.py` пишет из неё каталог собственных символов в ресурсах
`DesignSupport` и словарь «имя Apple → символ каталога». Всё, что DesignKit рисует, проходит
через `DesignKitSymbols.resolve`: при `DesignKitTheme.symbols == .phosphor` и найденной паре
получается собственный символ, иначе символ Apple. Набор по умолчанию в минорной версии —
`.apple`, поэтому без явного включения ни одно приложение не меняется.

**Стек:** SwiftUI и UIKit (iOS 26), каталог ресурсов SwiftPM (custom symbols, статический шаблон
3.0), Python 3 + svgelements 1.9.6, swift-testing, снапшот-тесты Gallery.

**Дизайн:** [2026-12-08-icon-set-design.md](2026-12-08-icon-set-design.md), решение
[decisions/2026-12-09-phosphor-icons.md](../../decisions/2026-12-09-phosphor-icons.md).

## Общие ограничения

- iOS 26+, Swift 5 language mode, сборка на Xcode 26 и 27.
- Релиз DesignKit с задачами 1–6 минорный: публичное API не удаляется и не переименовывается,
  набор по умолчанию `.apple`, существующие эталоны снапшотов не меняются.
- Phosphor 2.1.1 из `@phosphor-icons/core@2.1.1` (npm), лицензия MIT лежит в `Icons/phosphor/LICENSE`.
- Генератор работает в Linux: `pip install svgelements==1.9.6`.
- Один `.svg` в наборе символа не больше 30 000 байт.
- Имена в данных не мигрируют: CoreData, CSV и `IconSource` хранят имена Apple.
- Siri и App Shortcuts (`systemImageName:`) остаются на символах Apple.
- Заметка к выпуску в `.changes/`, английский, без длинных тире, версия токеном `vNext`.

## На что смотреть при проверке

1. Имя без пары (опечатка, имя из данных, `"\(n).circle"`): рисуется символ Apple, а не пустое
   место. Тесты: `unknownNameStaysApple`, `everyTableEntryIsInTheBundle` (задача 2).
2. `.symbolVariant(.fill)` и выбранная вкладка таб-бара на собственном символе берут заливку.
   Тест: `fillVariantFindsTheFillSet` (задача 5).
3. Крупный шрифт и начертание: символ растёт с Dynamic Type и становится жирнее с `.fontWeight`,
   как символ Apple. Тест: снапшот `componentsInPhosphor` в крупном шрифте (задача 5).
4. Виджеты и Live Activity — отдельные процессы: `DesignKitTheme.symbols` ставится и в их точке
   входа. Шаг в задачах 7–9.
5. Анимации, которым нужны слои (`variableColor`, `breathe`, Draw On): у собственного символа
   слоёв нет. Имена, которые так анимируются, в таблице `null` и остаются символами Apple.
   Тест: `test_layered_effects_stay_apple` (задача 1).

---

### Task 1: таблица соответствия на все символы проектов

Сейчас в `symbols.json` 20 пар пробы. Нужны пары на 536 имён (611 с `.fill`), которые встречаются
в коде DesignKit, Gallery, Tenra, Dalada и Platina.

**Файлы:**
- Изменить: `Icons/phosphor/symbols.json`, `scripts/build_symbols.py`
- Создать: `scripts/test_build_symbols.py`; SVG в `Icons/phosphor/{thin,light,regular,bold,fill}/`
- Изменить: `.github/workflows/ci.yml` (Linux-шаги и задача Gallery badges)

**Интерфейсы:**
- `symbols.json`: объект `{"<имя Apple без .fill>": "<имя Phosphor>" | null}`, ключи по
  алфавиту; `null` — пары нет, остаётся символ Apple.
- `build_symbols.py --import <папка пакета @phosphor-icons/core>` копирует пять начертаний
  каждой иконки из таблицы и удаляет те, что таблице не нужны.
- `build_symbols.py --unmapped <папка>...` печатает имена Apple из литералов Swift в этих папках
  (регулярное выражение из `sym_inventory`: `systemName:`, `systemImage:`, `Icon(`,
  `.sfSymbol(`, `symbol:`, `icon:`), у которых нет ключа в таблице; код выхода 0.

- [x] **Шаг 1: тесты** в `scripts/test_build_symbols.py` (unittest, как `test_migrate.py`):
  `test_every_phosphor_name_has_five_svgs` (у каждого не-`null` значения есть файл в пяти
  папках), `test_keys_are_bases` (ни один ключ не кончается на `.fill`),
  `test_layered_effects_stay_apple` (`wifi`, `antenna.radiowaves.left.and.right`,
  `waveform` — `null`), `test_unmapped_lists_literals_without_a_key` (во временной папке
  `Image(systemName: "foo.bar")` и `Label("x", systemImage: "heart")` → вывод содержит
  `foo.bar` и не содержит `heart`).
- [x] **Шаг 2:** `python3 scripts/test_build_symbols.py` — падает.
- [x] **Шаг 3:** `--import` и `--unmapped` в `build_symbols.py`.
- [x] **Шаг 4: таблица.** Имена — `--unmapped` по `Sources Gallery/Gallery` DesignKit и по
  исходникам трёх приложений (`origin/main`). Пару ищут по смыслу, а не по слову: имя Phosphor,
  его теги и категории из `dist/index.mjs` пакета, форма в `assets/regular`. Составные символы —
  ближайшая составная иконка Phosphor (`plus.circle` → `plus-circle`,
  `person.crop.circle.badge.plus` → `user-circle-plus`), иначе основная форма. `null`, где формы
  нет или нужна анимация по слоям. Цифры в круге — `number-circle-*`.
- [x] **Шаг 5:** `--import`, затем `python3 scripts/test_build_symbols.py` — проходит;
  `--unmapped` по тем же папкам печатает пусто.
- [x] **Шаг 6: CI.** В Linux-задаче с `test_migrate.py`: `pip install svgelements==1.9.6`,
  `python3 scripts/test_build_symbols.py`, `python3 scripts/build_symbols.py --check`. В задаче
  Gallery badges: `--unmapped` по DesignKit и трём приложениям, каждая строка вывода —
  `::warning`.
- [x] **Шаг 7:** коммит «Icons: a Phosphor pair for every symbol the apps draw».

### Task 2: каталог в пакете и API выбора набора

**Файлы:**
- Изменить: `scripts/build_symbols.py` (куда и что пишет), `Package.swift`,
  `Sources/DesignTokens/DesignKitTheme.swift`
- Создать: `Sources/DesignTokens/SymbolSet.swift`, `Sources/DesignSupport/DesignKitSymbols.swift`,
  `Sources/DesignSupport/DesignKitSymbols+Table.swift` (пишет генератор),
  `Sources/DesignSupport/Resources/Symbols.xcassets/` (пишет генератор),
  `Tests/DesignSupportTests/DesignKitSymbolsTests.swift`
- Удалить: `Gallery/Gallery/Assets.xcassets/Phosphor/`

**Интерфейсы (производит):**
- `public enum SymbolSet: String, CaseIterable, Sendable { case apple, phosphor }` (DesignTokens)
- `DesignKitTheme.symbols: SymbolSet = .apple` — `nonisolated(unsafe) public static var`, рядом
  с `accent` и `surface`, с тем же примером в `App.init()`.
- `public enum DesignKitSymbols` (DesignSupport):
  - `public enum Resolved: Equatable, Sendable { case system(String), custom(String) }`
  - `public static func resolve(_ name: String, in set: SymbolSet = DesignKitTheme.symbols) -> Resolved`
  - `public static let bundle: Bundle` (это `Bundle.module`)
  - `static let phosphor: [String: String]` — в сгенерированном файле: имя Apple (и `<имя>.fill`)
    → `ph.<имя Phosphor>` / `ph.<имя Phosphor>.fill`.
- Набор символа в каталоге называется по иконке Phosphor (`ph.gear-six`, `ph.gear-six.fill`):
  несколько имён Apple делят один набор.

- [x] **Шаг 1: тесты** `DesignKitSymbolsTests`: `appleKeepsTheName`
  (`resolve("heart.fill", in: .apple) == .system("heart.fill")`), `phosphorFindsOutlineAndFill`
  (`"heart"` → `.custom("ph.heart")`, `"heart.fill"` → `.custom("ph.heart.fill")`, `"gearshape"`
  → `.custom("ph.gear-six")`), `unknownNameStaysApple` (`"not.a.symbol"` →
  `.system("not.a.symbol")`), `nullPairStaysApple` (`"wifi"` → `.system("wifi")`),
  `everyTableEntryIsInTheBundle` (для каждого значения `phosphor`
  `UIImage(named:in: DesignKitSymbols.bundle, with: nil)` не `nil` и `isSymbolImage`).
  В `test_build_symbols.py`: `test_svg_size_budget` (каждый `.svg` ≤ 30 000 байт),
  `test_table_has_outline_and_fill`.
- [x] **Шаг 2:** генератор пишет каталог в `Sources/DesignSupport/Resources/Symbols.xcassets`
  и `DesignKitSymbols+Table.swift`; числа шаблона с двумя знаками после точки; `--check`
  сравнивает оба и печатает число наборов и общий размер. `Package.swift`: у `DesignSupport`
  `resources: [.process("Resources")]`.
- [x] **Шаг 3:** `SymbolSet`, `DesignKitTheme.symbols`, `DesignKitSymbols`.
- [x] **Шаг 4:** Python-тесты и `--check` проходят здесь; пуш; задача Package + Gallery
  собирается, `DesignKitSymbolsTests` зелёные в логе CI.
- [x] **Шаг 5:** коммит «DesignSupport: the Phosphor symbol catalog and DesignKitTheme.symbols».

### Task 3: символ по имени Apple в API SwiftUI и UIKit

**Файлы:**
- Создать: `Sources/DesignSupport/Image+Symbol.swift`, `Sources/DesignSupport/SymbolLabels.swift`
- Изменить: `Tests/DesignSupportTests/DesignKitSymbolsTests.swift`

**Интерфейсы (производит)** — каждое строит то же, что системный вызов с `systemImage:`, но
картинку берёт из `resolve`:
- `extension Image { public init(symbol name: String) }`
- `extension UIImage { public static func symbol(_ name: String, withConfiguration configuration: UIImage.Configuration? = nil) -> UIImage? }`
- `Label(_ titleKey: LocalizedStringKey, symbol: String)` и `Label<S: StringProtocol>(_ title: S, symbol: String)` (`@_disfavoredOverload`, как у SwiftUI)
- `Button(_:symbol:role:action:)` — оба вида заголовка, `role: ButtonRole? = nil`
- `Menu(_:symbol:content:)`, `Toggle(_:symbol:isOn:)`,
  `Tab(_:symbol:value:content:)` и `Tab(_:symbol:content:)`,
  `ContentUnavailableView(_:symbol:description:)` — оба вида заголовка

- [x] **Шаг 1: тест** `uiImageFollowsTheSet`: `UIImage.symbol("heart")` при `.phosphor` равен
  `UIImage(named: "ph.heart", in: DesignKitSymbols.bundle, with: nil)` по `pngData()`, при
  `.apple` — `UIImage(systemName: "heart")`; набор ставится и возвращается в `defer`.
- [x] **Шаг 2:** `Image(symbol:)` и `UIImage.symbol`: `.custom(name)` →
  `Image(name, bundle: DesignKitSymbols.bundle)`, `.system(name)` → `Image(systemName:)`.
- [x] **Шаг 3:** перегрузки в `SymbolLabels.swift` поверх `Label(title:icon:)` и
  `Tab(value:content:label:)`.
- [x] **Шаг 4:** пуш; CI собирает пакет и Gallery на Xcode 26 и 27, тест зелёный.
- [x] **Шаг 5:** коммит «DesignSupport: Image(symbol:), UIImage.symbol and the symbol: labels».

### Task 4: компоненты DesignKit через новый API, линт и перепись для приложений

**Файлы:**
- Изменить: каждое место в `Sources/`, где имя уходит в систему: `Icon.swift`
  (`sfSymbolView`), `Image(systemName:)` (18), `Label(…, systemImage:)` (10),
  `Button(…, systemImage:)` (2), `UIImage(systemName:)` (`ParticleCreatureSpeech.swift`),
  `Text(Image(systemName:))`
- Изменить: `scripts/designkit_lint.py`, `scripts/test_designkit_lint.py`, `scripts/migrate.py`,
  `scripts/test_migrate.py`
- Создать: `scripts/migrations/symbols.json`

**Интерфейсы:**
- Предупреждение линта `system-symbol` в `TOKEN_WARNINGS`: `Image(systemName:`,
  `UIImage(systemName:`, `(Label|Button|Menu|Toggle|Tab|ContentUnavailableView)\([^)]*systemImage:`.
  Не ошибка: приложения не краснеют при подъёме версии. Сообщение `print_warnings` своё у
  каждого правила.
- `migrate.py --rules symbols --source … [--apply]` выполняет `scripts/migrations/symbols.json`
  без проверки версий (`--from`/`--to` для него не нужны).

- [x] **Шаг 1: тесты.** Линт: `Image(systemName: "x")` и `Label("T", systemImage: "x")` →
  `system-symbol`; `StatTile(title: "T", systemImage: "x")`, `Image(symbol: "x")` и
  `AppShortcut(…, systemImageName: "x")` → ничего; `test_sources_draw_no_system_symbol` —
  `Sources/` DesignKit без `system-symbol`. Перепись: `Image(systemName: n)` → `Image(symbol: n)`,
  `Label(t, systemImage: "x")` → `Label(t, symbol: "x")`, тот же `Label` на трёх строках,
  `Button(t, systemImage: "x") {` → `Button(t, symbol: "x") {`, `UIImage(systemName: n,
  withConfiguration: c)` → `UIImage.symbol(n, withConfiguration: c)`, `Tab(t, systemImage: "x",
  value: v)` → `Tab(t, symbol: "x", value: v)`; `systemImageName:` и параметры компонентов
  DesignKit не трогает.
- [x] **Шаг 2:** `python3 scripts/test_designkit_lint.py && python3 scripts/test_migrate.py` — падают.
- [x] **Шаг 3:** правило линта, `--rules`, `symbols.json` (шаблоны переписи многострочные:
  флаг `re.S` в пределах одного вызова).
- [x] **Шаг 4:** `migrate.py --rules symbols --source Sources --apply`, остаток руками (`Icon`,
  `ParticleCreatureSpeech`); Python-тесты проходят.
- [x] **Шаг 5:** пуш; все снапшоты прежние (набор по умолчанию `.apple`), пакет и три
  приложения собираются.
- [x] **Шаг 6:** коммит «Components draw symbols through DesignKitSymbols; lint and rewrite for the apps».

### Task 5: Gallery — переключатель набора, страница Icons, снапшоты

**Файлы:**
- Изменить: `Gallery/Gallery/GallerySettings.swift`, `Gallery/Gallery/Showcase.swift`,
  `Gallery/Gallery/Screens/IconsScreen.swift`, `Gallery/SnapshotTests/PhosphorSnapshotTests.swift`
- Создать: `Gallery/SnapshotTests/SymbolSetSnapshotTests.swift`

**Интерфейсы:**
- `GalleryTheme.symbols: SymbolSet?` (у всех трёх приложений `.apple`, пока приложение не включило
  Phosphor; задачи 7–9 переключают свой пресет), `GallerySettings.symbols` и
  `setSymbols(_:)`: ставит `DesignKitTheme.symbols` до смены состояния и `renderKey += 1`, как
  `select(_:)`.
- На холсте рядом с размером текста и направлением — «Icons: Apple / Phosphor».
- `IconsScreen` берёт символы только через `Image(symbol:)`; `PhosphorIcons` удаляется. Новый
  раздел «Every symbol»: строка на каждый ключ таблицы — символ Apple, иконка Phosphor, имя, с
  поиском по имени; `null` подписан «Apple».

- [x] **Шаг 1: тесты.** `SymbolSetSnapshotTests.componentsInPhosphor` — одна карточка:
  `UniversalRow` с иконкой, `DSButton` с `systemImage`, `StatTile`, `SectionHeader` со значком,
  `Icon` на плашке, при `DesignKitTheme.symbols = .phosphor` с возвратом в `defer`, как
  `FoundationsSnapshotTests` с акцентом. `fillVariantFindsTheFillSet`: `ImageRenderer` от
  `Image(symbol: "heart").symbolVariant(.fill)` и от `Image(symbol: "heart.fill")` при
  `.phosphor` дают одинаковый `pngData()`.
- [x] **Шаг 2:** переключатель, пресеты, страница.
- [x] **Шаг 3:** пуш; ручной запуск CI с `record_snapshots: missing`; посмотреть записанные PNG
  (Phosphor в светлой, тёмной теме и крупном шрифте); `phosphorNextToApple` — `failed`, если он
  сдвинулся от новых чисел шаблона. Если `fillVariantFindsTheFillSet` красный — `symbolVariant`
  не находит заливку у собственного символа: остановиться и сообщить владельцу (выбранная
  вкладка будет контуром).
- [x] **Шаг 4:** коммит «Gallery: the symbol set on the canvas and every pair on Foundations → Icons».

### Task 6: документы и выпуск DesignKit

**Файлы:**
- Изменить: `docs/design-system.md` (Icon: наборы символов, правило «символ по имени Apple через
  `Image(symbol:)`»), `docs/agents.md` (правило 2 и проверка перед пушем), `CLAUDE.md`
  (`Resources/Symbols.xcassets`, хук `DesignKitTheme.symbols`), `docs/gallery-structure.md`
- Создать: `.changes/focused-noether-2026-12-09-phosphor.md` (`bump: minor`)
- Перенести: `docs/backlog/2026-12-09-phosphor-designkit.md` в `docs/archive/backlog/` (`done`,
  номер PR) тем же PR; работа в приложениях — задачи в их `docs/backlog/`

- [x] **Шаг 1:** заметка: `### Added` (`SymbolSet`, `DesignKitTheme.symbols`, `Image(symbol:)`,
  `UIImage.symbol`, `symbol:` у `Label`, `Button`, `Menu`, `Toggle`, `Tab`,
  `ContentUnavailableView`, каталог Phosphor), `### Migration` (как включить: строка в
  `App.init()` и в точке входа расширений, `migrate.py --rules symbols`), `### Gallery and
  tooling`. `changelog.py check`, `release.py check --base origin/main` — проходят.
- [x] **Шаг 2:** PR, CI зелёный, мерж (владелец разрешил мержить самому); бот выпускает 8.29.0
  и сборку Gallery в TestFlight.
- [x] **Шаг 3:** владельцу: Foundations → Icons → «Every symbol», список пар, которые надо
  поменять; правки — патч-версией.

### Tasks 7–9: приложения (по сессии, в репозитории приложения)

Состояние (2026-12-11): все три приложения на Phosphor, пресеты Gallery — `.phosphor`.
Platina — её PR 21 (приложение и виджеты); Tenra — её #183 (DesignKit 8.32.0, приложение и
виджеты, контрол Пункта управления на символе Apple); Dalada — её #91 (DesignKit 8.32.0,
приложение и Live Activity).

Порядок: Platina → Dalada → Tenra. Начинать после задачи `2026-12-09-phosphor-size` (каталог —
отдельный продукт `DesignKitPhosphor`) и когда workflow **DesignKit update** приложения
поднял версию до выпуска задачи 6 (или запустить его вручную).

- [x] **Шаг 1:** задача в `docs/backlog/` приложения, ветка `claude/…`.
- [x] **Шаг 2:** `python3 <DesignKit>/scripts/migrate.py --rules symbols --source <папки Swift> --apply`;
  остаток по `designkit_lint.py tokens` (`system-symbol`) руками; `systemImageName:` App
  Shortcuts не трогать.
- [x] **Шаг 3:** продукт `DesignKitPhosphor` в цели приложения и в каждом расширении, где
  включается набор; `DesignKitTheme.symbols = .phosphor` рядом с `accent` в `App.init()` и в точке
  входа расширения виджетов (Live Activity там же): Platina `PlatinaApp`, `PlatinaWidgets`;
  Dalada `AppEnvironment`, `DaladaWidgets`; Tenra `DesignKitBridge.configure()`, `TenraWidgets`.
- [x] **Шаг 4:** документ DesignKit приложения (Platina `docs/domains/design.md`, Dalada
  `CLAUDE.md` «Компоненты интерфейса», Tenra `docs/design-system.md`); заметки к выпуску
  приложения на всех его языках, если изменение уходит пользователям.
- [x] **Шаг 5:** пуш, CI приложения зелёный, PR, мерж; сборка в TestFlight; владелец смотрит на
  телефоне.
- [x] **Шаг 6:** PR в DesignKit: пресет приложения в Gallery — `.phosphor`.

Tenra включает набор только после задачи 10: иначе иконки категорий, которые человек выбрал в
пикере (551 символ, хранятся в CoreData), останутся символами Apple среди Phosphor.

### Task 10: пикер иконок на Phosphor

`IconCatalog` (DesignSupport) предлагает 551 символ Apple. Решение владельца (2026-12-09): при
`.phosphor` пикер показывает только символы с парой Phosphor, по одному на иконку Phosphor
(меньше форм, один стиль); таблица растёт на имена каталога. Сохранённое имя без пары рисуется
символом Apple. Задача `2026-12-09-phosphor-picker`.

- [x] Пары для 190 имён каталога без строки в таблице (149 пар, 41 `null`), +107 иконок.
- [x] `IconCatalog.offeredGroups(in:)`, `.offeredFrequentlyUsed(in:)`, `search(_:groupTitles:in:)`;
  `IconPicker` берёт набор приложения и пропускает пустые группы.
- [x] Тесты `IconCatalogTests`: `phosphorOffersOneSymbolPerIcon`, `phosphorSearchStaysInTheSet`,
  `leftOutNameStillDraws`, `appleOffersTheWholeCatalog`.

### Task 11: мажорная версия

В 9.0.0 (вместе с [migration-9.0.md](../../migration-9.0.md)): `DesignKitTheme.symbols` по
умолчанию `.phosphor`, `system-symbol` — ошибка линта, правило `symbols` входит в
`migrations/9.0.0.json`. Только когда все три приложения включили набор. Сайты на shadcn/ui
берут тот же набор (`@phosphor-icons/react`) отдельными задачами в своих репозиториях.
Задача `2026-12-11-phosphor-default`; мелочи финального ревью 8.29.0 — `2026-12-11-phosphor-leftovers`.
Сделано в 9.0.0 (ветка `claude/project-thread-xxu51g`): обе задачи закрыты, план завершён.
