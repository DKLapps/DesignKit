# DesignKit и крупные дизайн-системы: сравнение (октябрь–декабрь 2026)

С чем сравнивали: **Apple HIG** (iOS 26), **Material Design 3** (Google), **Fluent 2** (Microsoft,
версия для iOS), **Carbon** (IBM), **Polaris** (Shopify), **Atlassian Design System**. Первые три —
мобильные, последние три — в основном веб, но набор компонентов у всех похож, и пробелы видны
сразу. В ноябре 2026 — ещё **Astryx** (Meta): раунд 4; в декабре 2026 — **iOS 27 SDK и HIG**
после WWDC26: раунд 5 в конце файла.

## Принцип: что DesignKit делает сам, а что берёт у iOS

DesignKit — дизайн-система поверх SwiftUI, а не замена ему. Системные контролы iOS уже выглядят
как часть платформы (Liquid Glass, Dynamic Type, VoiceOver, RTL), поэтому мы их **не дублируем**,
а используем со своими токенами: `Toggle`, `Picker`, `DatePicker`, `Stepper`, `Slider`, `Menu`,
`.sheet`, `.alert`, `.confirmationDialog`, `TabView`, `NavigationStack`, `.searchable`,
`ShareLink`, `PhotosPicker`, `ProgressView()` (спиннер), подсказки — `TipKit`.

Свой компонент нужен, когда системного нет или когда оба приложения должны выглядеть одинаково
там, где системный вид не подходит (карточки, строки, бейджи, графики, суммы).

Обозначения: ✓ есть · **+** добавлено в этих раундах (0.4.0–0.7.0) · ○ системный компонент iOS ·
— нет · ✗ нет, кандидат.

Таблицы составлены по публичным спискам компонентов систем. Названия и границы компонентов у всех
разные (у Carbon «Tile», у Atlassian «Lozenge», у Fluent «Pill button bar»), поэтому отметка
значит «есть близкий по назначению компонент», а не точное совпадение.

## Компоненты

### Действия

| Компонент | HIG | M3 | Fluent | Carbon | Polaris | Atlassian | DesignKit |
|---|---|---|---|---|---|---|---|
| Кнопка (основная / второстепенная) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `DSButton`, `.dsButton` (2.0.0) |
| Кнопка в состоянии загрузки | — | — | — | ✓ | ✓ | ✓ | **+** `DSButton(isLoading:)` |
| Иконка-кнопка / FAB | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `DSButton(iconPlacement: .only / .top)`, `PlusTabLabel` |
| Сегменты / группа кнопок | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `SegmentedPicker` |
| Меню, кнопка с меню | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ○ `Menu`; ✓ `UniversalFilterButton` |

### Ввод

| Компонент | HIG | M3 | Fluent | Carbon | Polaris | Atlassian | DesignKit |
|---|---|---|---|---|---|---|---|
| Текстовое поле, многострочное | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `FormTextField` (`.multiline`) |
| Счётчик символов у поля | — | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `FormTextField(limit:)`, `MessageComposer(limit:)` (4.1.0) |
| Поиск | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ○ `.searchable`; **+** недавние запросы и подсказки `.dsSearchSuggestions` (3.5.0) |
| Чекбокс / радио | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `SelectionIndicator` (+ `tint`) |
| Строка с переключателем | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `UniversalRow(accessory: .toggle)` (`ToggleSettingsRow` до 7.0.0) |
| Чипсы: выбор одного | — | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `ChipPicker` |
| Чипсы: фильтр из нескольких | — | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `ChipPicker(selection: Set)` |
| Дата / время | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `UniversalRow(accessory: .date)`, `DateButtons` |
| Слайдер, степпер | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `UniversalRow(accessory: .slider / .stepper)` |
| Рейтинг | ✓ | — | — | — | — | — | **+** `Rating`, `RatingPicker` |
| Сводка оценок (средняя и полоски по звёздам) | ✓ | — | — | — | — | — | **+** `RatingSummary` (4.1.0) |
| Цвет | ✓ | — | — | — | — | — | ✓ `UniversalRow(accessory: .colors)` |
| Файл | ✓ | — | — | ✓ | ✓ | — | ✓ `DocumentPicker` |
| Ввод суммы, калькулятор | — | — | — | — | — | — | ✓ `CalculatorKeypad`, `AmountInput` (специфика финансов) |
| Ввод тегов (token field) | ✓ | ✓ | — | ✓ | ✓ | ✓ | **+** `TagInput` (0.7.0), `FlowLayout` для переноса чипсов |

### Отображение

| Компонент | HIG | M3 | Fluent | Carbon | Polaris | Atlassian | DesignKit |
|---|---|---|---|---|---|---|---|
| Аватар | — | — | ✓ | — | ✓ | ✓ | **+** `Avatar` |
| Группа аватаров | — | — | ✓ | — | — | ✓ | **+** `AvatarGroup`; ✓ `PackedCircleIcons` (облако) |
| Бейдж / тег / лозенж | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `Badge`, `TrendBadge`; ✓ `StatusIndicatorBadge` |
| Карточка | — | ✓ | ✓ | ✓ | ✓ | — | ✓ `cardStyle()`, `FinanceCard`, `InsightsStatCard` |
| Показатель (KPI) | — | — | — | — | — | — | **+** `StatTile` (паттерн дашбордов; нужен Dalada) |
| Строка списка | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `UniversalRow` — одна строка с аксессуаром для форм, настроек и деталей (7.0.0) |
| Заголовок секции | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `SectionHeader` (пять стилей, с действием в конце строки) |
| «Показать ещё» для текста | — | — | — | — | — | — | **+** `ExpandableText` (паттерн App Store; отзывы и статьи Dalada) |
| Раскрывающийся блок | ✓ | ✓ | — | ✓ | ✓ | ✓ | ○ `DisclosureGroup` |
| Пустое состояние / ошибка | — | — | — | ✓ | ✓ | ✓ | ✓ `EmptyState` (`.error` с «Повторить») |
| Карусель | — | ✓ | — | — | — | — | ✓ `UniversalCarousel`, `PhotoCarousel` (2.8.0) |
| Графики | ✓ | — | — | ✓ | ✓ | — | ✓ `OrbChart`, датчики; **+** `LineChart`, `BarChart`, `ChartSwitcher`, `Sparkline`, `HeroSparkline` |
| Календарь месяца с отметками | — | ✓ | ✓ | — | ✓ | ✓ | **+** `MonthCalendar` (0.7.0, из Tenra `SubscriptionCalendarView`) |
| Таймлайн (лента событий) | — | — | — | — | — | — | **+** `ActivityTimeline` (0.7.0) |
| Таблица данных | — | — | — | ✓ | ✓ | ✓ | — на телефоне это список |
| Дозагрузка списка (бесконечная прокрутка) | — | ✓ | — | ✓ | ✓ | ✓ | **+** `LoadMoreFooter`, `.onReachEnd` (4.1.0) |

### Обратная связь и загрузка

| Компонент | HIG | M3 | Fluent | Carbon | Polaris | Atlassian | DesignKit |
|---|---|---|---|---|---|---|---|
| Тост / снэкбар | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `MessageBanner` |
| Снэкбар с действием («Отменить») | — | ✓ | ✓ | ✓ | ✓ | ✓ | **+** `MessageBanner(actionTitle:action:)` |
| Сообщение в потоке / баннер | — | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `InlineStatusText`, `RecommendationBox` |
| Полоса и кольцо прогресса | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `LinearProgressBar` (**+** `value:`), `ProgressRing` |
| Спиннер | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ○ `ProgressView()` |
| Скелетон (заглушка загрузки) | — | — | ✓ | ✓ | ✓ | ✓ | **+** `Skeleton`, `SkeletonRow`, `.skeleton(isLoading:)`; плавная смена на контент `SkeletonReveal` (2.3.0) |
| Шаги процесса | — | — | — | ✓ | — | ✓ | **+** `StepTracker` |
| Подсказка / тултип / коучмарк | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ `Tooltip` (2.0.0), `.attentionPulse` (2.2.0), `.spotlight` (2.6.0); ○ `TipKit` для подсказок |
| Индикатор «печатает» | ✓ | — | — | — | — | ✓ | **+** `TypingIndicator` (2.2.0) |
| Праздничный эффект (конфетти) | — | — | — | — | — | — | **+** `.celebration` (2.2.0), `.completionMoment`, `.ripple` (2.3.0) |
| Плавающая кнопка с меню (speed dial) | — | ✓ | ✓ | — | — | — | **+** `GlassActionMenu` (2.3.0, перетекание Liquid Glass) |
| Тактильный отклик по смыслу | ✓ | — | — | — | — | — | **+** `HapticCue` (2.3.0) |
| Диалог, шторка | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ○ системные; ✓ `EditSheetContainer` |
| Запрос разрешения (до системного) | ✓ | — | — | — | — | — | **+** `PromptSheet` (праймер с 0.7.0, с 2.0.0 одна шторка с вопросом, общая для обоих приложений) |
| Онбординг | ✓ | — | — | — | — | ✓ | **+** `OnboardingPager`, `OnboardingPage`, `HeroSymbol` (0.7.0); ✓ шаги Tenra |

### Навигация

Таб-бар, навбар, сайдбар, индикатор страниц, нижняя панель — системные (○). DesignKit добавляет
только `PlusTabLabel` (вкладка-действие «+»). Хлебные крошки и пагинация — веб, на iOS не нужны.

## Токены

| | Крупные системы | DesignKit |
|---|---|---|
| Цвета | Роли: поверхность / контейнер / текст / акцент / статусы (M3: ~30 ролей) | `AppColors` по ролям (8.21.0): `Background` (`page`, `card`, `sheet`, `floating`, `container`, `containerStrong`), `Text` (3 уровня, `action`, на тёмном), акцент (`DesignKitTheme.accent`, `accentFill`), `Status` (`positive`, `negative`, `warning`, `info` и их `…Text`), `Border`, `Data` (цвета данных и серий), `Palette`; финансовые цвета — у приложения |
| Типографика | 10–15 стилей, Dynamic Type | `AppTypography`: 10 стилей (h1–h4, body, bodySmall, caption…), Inter, Dynamic Type |
| Отступы | 4/8-pt сетка | `AppSpacing`, 4-pt сетка |
| Скругления | 4–6 ступеней | `AppRadius` |
| Раскладка | Ширина колонки для чтения, адаптивная сетка (HIG Layout: readable content guide, size classes; M3 window size classes) | `AppLayout` и `.readableWidth()` (8.13.0): колонка до 720 pt на iPad и Mac, сетка карточек `cardColumns()`; основная колонка и боковая — `AdaptiveColumns` (8.15.0); список и деталь — системный `NavigationSplitView` |
| Анимация | Токены длительности и кривых (M3 motion, Fluent motion) | `AppAnimation`, уважение Reduce Motion, `AmbientMotionGate` |
| Глубина | Тени / elevation | Liquid Glass (`glassEffect`) вместо теней |

Токены по составу на уровне крупных систем. Отличие — цветовые роли «контейнеров» (M3
`surfaceContainer…`) у нас сведены к трём фонам. Для двух приложений этого хватает, а с третьим
приложением или тёмной темой с несколькими уровнями поверхностей стоит добавить роли.

## Что добавлено в этих раундах

Коротко, по раундам сравнения. Полный список изменений каждой версии и переход на неё —
[CHANGELOG.md](../CHANGELOG.md) (и экран Updates в Gallery).

- **0.4.0** — из Dalada и Tenra: `BadgeView`, `TrendBadge`, `StatTile`, `AvatarView`,
  `RatingView` / `RatingPicker`, `ChipPicker`, `LinearProgressBar(value:)`, `SelectionIndicator(tint:)`.
- **0.5.0** — графики трендов на общей модели `ChartPoint`: `LineChart`, `BarChart`,
  `ChartSwitcher`, `HeroSparkline`, `Sparkline`, `ChartSelectionBanner`.
- **0.6.0** — пробелы по сравнению с крупными системами: `SkeletonView` / `.skeleton`,
  `LoadingButtonLabel`, `StepTracker`, `ToggleSettingsRow`, `AvatarGroup`, `ChipPicker` с
  множественным выбором и иконками, `ExpandableText`, `MessageBanner` с действием.
- **0.7.0** — кандидаты прошлого раунда: `PermissionPrimerView` (общий экран запроса
  разрешения, меняет вид экрана в Tenra), `OnboardingPager` / `OnboardingPage` / `HeroSymbol`,
  `MonthCalendar` / `CalendarRange` (из Tenra), `ActivityTimeline`, `TagInput`, `FlowLayout`;
  `OnboardingStepIndicator(symbols:)`; стабильные цвета категорий (`CategoryColors.paletteIndex`).
- **1.0.0** — первая мажорная версия: удалены устаревшие API, которые не использует ни одно
  приложение (`BudgetProgressBar`, `BudgetProgressCircle`, `ExpenseIncomeProgressBar`,
  `DonutChart`, `ChartDisplayMode`, `inlineFieldStyle`, `inlineNoteStyle`). Снапшот-тесты
  покрывают внешний вид компонентов (docs/snapshots.md).
- **1.1.0** — первая партия переноса из Tenra (компоненты, которые нужны только Tenra, с нейтральными
  именами): `TotalsCard`, `LimitProgressCard`, `WeightBreakdownCard`, `CalculationCard`,
  `NetAmountRow`, `ScheduleRow`. Модели Tenra в них не попали: Tenra передаёт данные через
  переходники.
- **1.2.0** — вторая партия: `ComparisonCard`, `CashFlowCard`, `ScoreGaugeCard`, `ScoreCard`,
  `TargetProgressCard`, `RecurringPaymentCard`, `PayoffProgressCard`, `BreakdownRow`,
  `AmountPercentageView`. В Tenra остались переходники со старыми именами.
- **1.3.0** — крупный шрифт (AX1–AX5): `ComparisonCard`, `TotalsCard`, `InsightEntityRow`,
  `BreakdownRow` и `MenuPickerRow` раскладываются в столбик вместо обрезки и переносов посреди
  слова. На обычных размерах вид прежний.
- **1.4.0** — единое правило отступов (design-system.md §10): `ScheduleRow` и `NetAmountRow`
  получили вертикальный отступ пресета строк `.info` (8), как остальные строки.
- **1.5.0** — третья партия: `BalanceCard`, `SelectableBalanceCard`, `BalanceRow`,
  `ProgressRingRow`, `ProgressRingTile` (с `LimitProgress`), `MetricCard`,
  `GradientOrbsBackground`, `PromptSheet`. В Tenra остались переходники со старыми именами.
- **1.5.1** — крупный шрифт в новых строках: в `BalanceRow` сумма начисления встаёт под подпись,
  в `ProgressRingRow` «потрачено», «/ лимит» и доля идут тремя строками вместо «185… / 250…».
- **1.6.0** — семантические цвета v2: группы `AppColors.Text`, `.Background` (уровни `base` /
  `elevation1–3`, нейтральные контейнеры, заливки), `.Status` (со светлыми `…Pale`), `.Border`;
  модификаторы `OnDark` / `OnLight` (одинаковы в обеих темах); `AppColors.pale(_:)`. Старые плоские
  имена — псевдонимы, цвета не изменились.
- **1.7.0** — суммы: скрытие (`.amountsHidden()`, «•••• ₸» во всех `FormattedAmountText`, кнопка
  `AmountVisibilityToggle`), знак `sign: .always` с настоящим минусом «−», валюта кодом, символом
  SF или без неё (`currencyDisplay`); `StatusBanner` (уведомление, которое остаётся на экране, по
  устройству как `RecommendationBox`); `SkeletonText` (заглушка строки по стилю текста);
  `appButton(вид, роль, размер)` поверх системных стилей Liquid Glass; `.fadeTruncation()`.
- **1.8.0** — вид: цифры сумм табличные (`AppTypography.numbers(_:)`, все цифры одной ширины,
  суммы в столбце выравниваются, меняющаяся сумма не прыгает); все цветные подложки бейджей, плашек
  и иконок на `AppColors.pale(_:)` (12% в светлой теме, 24% в тёмной, раньше 10–15% везде по-разному).
  Скрытие сумм дошло до легенды `HeroProportionBar` и подсказки `HeroBarPair`, для своего текста
  приложения есть `Formatting.hiddenAmount(currency:)`.
- **1.10.0** — скелетон у каждого компонента с данными (`BalanceCardSkeleton`, `UniversalRowSkeleton`,
  `LineChartSkeleton`, …, около 70): контейнер и скругление компонента как есть, серые формы
  вместо текста, сумм, иконок и графиков; форма без своего скругления берёт «мягкое»
  `AppRadius.soft`. Один блик на весь скелетон, `.skeletonShimmer(false)` его останавливает.
  Последняя партия из Tenra: `CheckmarkRow` (строка списка выбора в фильтрах),
  `ProgressRingTileGrid` (сетка категорий с суммами), `.carouselItemTransition()`; и компоненты,
  ждавшие хуков: `EditableHero`, `IconPicker` (с каталогом `IconCatalog` на 550 символов и поиском
  на 11 языках), `CurrencyPickerMenu`, `CurrencyAmountInput`, `CurrencyList`. Новые хуки:
  `DesignKitLogoCatalog` (бренды выбора иконки) и `DesignKitCurrencyConverter.convertSync`.
  Экраны фильтров и секции главного экрана остались в Tenra: это экраны над моделями приложения.
- **1.11.0** — `CategoryColors.pickerPalette`: в выборе цвета категории 30 цветов вместо 14
  (14 цветов хеша, затем 16 глубоких и нейтральных оттенков); палитра хеша осталась из 14.
- **1.12.0** — `MessageComposer`: поле сообщения внизу переписки (комментарии, ответы) на Liquid
  Glass, растёт до пяти строк, кнопка отправки внутри, цитата того, на что отвечают, ошибка
  отправки над полем. Вторая партия из Dalada, с нейтральными именами и скелетонами: `PersonRow`,
  `CommentRow` (с цитатой `MessageQuote`), `ThreadCard`, `ReviewCard`, `ReactionButton`,
  `AchievementMedal` / `AchievementTile` / `AchievementProgressRow`, `ChecklistRow` /
  `ChecklistSummaryRow`, `StatsStrip`, `StreakCard`, `ThumbnailCard` / `ThumbnailRow`. Загрузка
  фото, реакции, модерация и каталог достижений остались в Dalada и приходят слотами и строками.
- **1.13.0** — порядок, без новых компонентов и без изменения вида. Размеры иконок — две шкалы с
  именами как у отступов: глифы `AppIconSize.xs…xl` и плашки `AppIconSize.Tile.xs…xxxl`
  (`avatar`, `mega`, `ultra` и другие — устаревшие синонимы тех же значений). `BrandLogoView`
  стал движком `IconView(source: .brandService)`. `primaryButton()`/`secondaryButton()` описаны
  как сокращения `appButton`. Исходники и Gallery разложены по назначению компонента
  (docs/gallery-structure.md, сравнение с HIG, Material 3, Atlassian, Ant); у каждого компонента
  в Gallery своя страница с параметрами и состояниями, скелетон — состояние «Loading».
- **1.14.0** — строка «≈» в `CurrencyAmountInput`: параметр `equivalentCurrency` (валюта счёта:
  сумма в другой валюте показывается в валюте счёта, сумма в собственной иностранной валюте
  счёта в базовой; без параметра в базовой, как раньше). Без курса строка пропадает, а не держит
  прежнее число; одна конвертация за раз, и последний ввод побеждает более медленную старую.
- **1.15.0** — третий круг аудита приложений. `SectionHeaderView` получил действие в конце строки
  (`trailing`: «Все», кнопка, спиннер), которое Dalada собирала вручную в пяти местах. `SliderRow`
  из Tenra: строка настройки со слайдером, значением справа и подсказкой. Компоненты берут
  смысловые цвета `AppColors.Background.*` и `AppColors.Text.*` вместо плоских `bgCard`,
  `textPrimary` и других (вид не меняется); ещё семь компонентов и два скелетона графиков под
  снапшот-тестами.
- **2.0.0** — один компонент на одну вещь. `DSButton`: заголовок с иконкой слева, справа, сверху
  (плитка) или одна иконка, вид × роль × размер, форма, во всю ширину, загрузка; стиль
  `.dsButton` для своей подписи. Он заменяет `appButton`, `primaryButton`/`secondaryButton`,
  `LoadingButtonLabel`, `BulkDeleteButton` и `EntityActionButton`. `SectionHeader` получил стили
  `.list` (бывший `SettingsSectionHeaderView`) и `.card` (бывший `DateSectionHeaderView`);
  `PromptSheet` стал и праймером разрешения (бывший `PermissionPrimerView`): асинхронное главное
  действие с загрузкой, крупнее заголовок и текст. Имена компонентов без `View` и `App`
  (`SectionHeader`, `EmptyState`, `Avatar`, `Badge`, `Icon`, …), старые остались устаревшими
  синонимами; токены (`AppColors`, `AppSpacing`, …) сохранили префикс. 40 pt стали глифом
  `AppIconSize.xxl`: плашка начинается с `Tile.sm` 44, меньше ей не хватает отступов. Удалены
  имена размеров, устаревшие в 1.13.0, и `BrandLogoView`. Новый `Tooltip`: непрозрачная подсказка
  с хвостиком, в нём сумма столбца `HeroBarPair`. Исправлено: `SegmentedPicker` реагирует на
  короткое нажатие (стекло поверх больше не забирает касание), аватары `AvatarGroup` непрозрачны,
  `PackedCircleIcons` рисует символ на бледной подложке его цвета. Переход: docs/migration-2.0.md.
- **2.1.0** — `AmountRow`: одна строка с суммой вместо четырёх. Стиль `.list` (имя `h4`, значение
  под ним: бывшие `BalanceRow` и `ProgressRingRow`) и `.info` (имя `body`, значение справа: бывшие
  `BreakdownRow` и `InsightEntityRow`); значение — сумма, доля или лимит с кольцом вокруг иконки.
  Старые имена стали обёртками с теми же пикселями. Строка с лимитом держит место кольца и без
  лимита, поэтому категории с бюджетом и без него больше не идут лесенкой. `CategoryColors.color(for:)`
  вместо `hexColor(for:)`: метод возвращает цвет, а не hex.
- **2.2.0** — движение и эффекты (docs/motion.md). Пружины по назначению (`snappy`, `smooth`,
  `bouncy`, `expressive`) и бюджеты длительностей. Анимированные SF Symbols по смыслу: символ
  дорисовывается при появлении (Draw из SF Symbols 7) в `HeroSymbol`, `EmptyState`, `StepTracker`,
  отскок на каждое нажатие `DSButton`, покачивание у ошибок, Magic Replace в глазе скрытия сумм
  и в отметках выбора, «дыхание» и «в работе» для живых состояний. Переходы `.popIn`, `.riseIn`,
  `.textReveal`, которые при Reduce Motion становятся растворением. Новые эффекты: конфетти
  `.celebration`, искры `.sparkleBurst` (в `ReactionButton`), блик `.shine`, кольца внимания
  `.attentionPulse`, `AuroraBackground` (живой mesh-градиент), наклон за пальцем
  `.interactiveTilt`, появление при прокрутке `.scrollReveal`, текст по буквам
  `.textRevealOnAppear`, `TypingIndicator`. Всё лёгкое: системные эффекты, Canvas с путями от
  времени, одноразовые эффекты живут только пока играют, циклы под `AmbientMotionGate`;
  `.designKitMotion(false)` останавливает всё.
- **2.3.0** — второй раунд движения. Перетекание Liquid Glass (`GlassActionMenu`), живые суммы
  (`LiveAmountText`: докрутка от нуля и вспышка изменения), графики прорисовываются
  (`.chartDrawIn` в `LineChart`, `BarChart`, `HeroSparkline`), момент завершения
  (`.completionMoment`, `ProgressRing(celebratesCompletion:)`, полосы чек-листа и цели),
  скелетон перетекает в контент (`SkeletonReveal`), хаптики по смыслу (`HapticCue`: тики
  слайдера и сегментов, паттерн праздника), градиентные SF Symbols в героях и пустых
  состояниях, шапка от прокрутки (`.scrollHero`), параллакс в онбординге и рябь на
  Metal-шейдере (`.ripple`). Шейдеры поставляются скомпилированными, приложениям не нужен
  Metal Toolchain.
- **2.4.0** — голос на экране. `VoiceWave`: ленты света в палитре Aurora поднимаются с каждым
  слогом, или жидкий шар (`.orb`), который набухает от голоса; фаза `.thinking` успокаивает
  волну и пускает по ней блик. `EdgeGlow(level:)` вместо `SiriGlow` и `SiriWave`: свет по краю
  экрана на Metal, без размытия, растёт и ускоряется от голоса. `.borderBeam` стал кометой по
  самому контуру, `.thinkingShimmer` переливает текст «Слушаю…», «Анализирую…».
- **2.5.0** — неподвижный свет для фонов. `AuroraBackground(_ spots:)`: пятна цвета по весам в
  одной неподвижной сетке, без размытия, вместо `GradientOrbsBackground`; при смене данных
  сетка перетекает за 0,6 с. `.accentGlow` по умолчанию рисуется полосой Aurora (`.soft` —
  прежний размытый круг). `.grain()` против полос в тёмной теме. Фоны под Liquid Glass не
  двигаются: иначе стекло пересчитывается каждый кадр.
- **2.6.0** — поверхности и моменты. `.holographic()`: голографическая фольга, переливается от
  пальца (вместе с `.interactiveTilt`). `.transition(.dissolve)`: удаление рассыпается в пыль.
  `ScrambleText`: результат «расшифровывается» по буквам. `.spotlight`: коучмарк, экран
  затемняется кроме вырезанного элемента, рядом `Tooltip`.
- **2.7.0** — эффекты внутри карточек: `BalanceCard(isLive:)` (баланс докручивается и
  вспыхивает при изменении), `ScoreGaugeCard` / `ScoreCard(decodesScore:)` (балл «расшифровывается»).
- **2.8.0** — аудит, раунд 4, из Dalada: фото (`PhotoTile`, `PhotoStrip`, `PhotoGrid`,
  `PhotoCarousel`, `PhotoViewer` с масштабом щипком и двойным тапом), картинки для Stories
  (`ShareCardSheet`, `ShareCardFrame`, `ShareCard.Format` / `.Style`), `LiveSessionBar` в
  аксессуаре панели вкладок, `DownloadRow` для офлайн-загрузок, `ArticleBody`,
  `ChipPicker(allTitle:)`, `PersonRow(style: .card)`.
- **2.9.0** — аудит, раунд 4, из Tenra: `TransactionRow` (строка операции и перевода),
  `SnapCardPicker` (выбор карточкой в ряду с доводкой), `OptionCardPicker`,
  `StreamingText` (текст по словам с подсветкой), `DateRangePickerSheet`, `.cascadeIn`,
  `PagerArrows`, `.progressOverlay`, `FlowLayout(alignment:)`. Редизайн `PackedCircleIcons`:
  глянцевые шарики (прежний вид — `.flat`). Шкала `HeroHalfGauge` в стеклянной карточке
  рисуется одной картинкой: маркеры больше не просвечивают.
- **3.0.0** — мажорный выпуск: удалены все устаревшие имена (ни одно приложение их не
  использовало), стекло `cardStyle()` рисуется за содержимым (цвета внутри карточек точные),
  `TransactionRow` на крупном шрифте ставит суммы под текст. Для форм Dalada: `StepperRow`,
  `EditSheetContainer(isSaving:)`, `NavigationPickerRow`, `FormTextField(.row)`, строки
  переключателя и действия без иконки.
- **3.1.0** — `RemotePhoto`: фото по ссылке со скелетоном через хук `DesignKitPhotoLoader`;
  `ChipPicker(inset:)` для чипов в карточке формы, `ActionRowLabel` — подпись-строка для
  `PhotosPicker`.
- **3.2.0** — `SectionHeader` рисует значок до заголовка и после него (`trailingSystemImage`) в
  любом стиле; `.list` слит с `.compact` (без своих отступов), имя `.list` устарело.
- **3.3.0** — `PackedCircleIcons`: блик шариков мягче, новые стили `.fan` (веер карт по дуге,
  раздача и отблеск) и `.orbit` (шарики на наклонной орбите вокруг самого крупного).
- **3.4.0** — суммы снова обычными (пропорциональными) цифрами: `AppTypography.numbers(_:)`
  больше не делает их табличными (с 1.8.0 суммы выглядели моноширинными). Свечение героя
  `.accentGlow(.aurora)` в оттенках одного цвета: тон ±12° вместо ±60°, через
  `AuroraBackground.palette(around:spread:)`.
- **3.5.0** — поиск с подсказками: `.dsSearchSuggestions` после `.searchable` — недавние запросы
  (`RecentSearches`, хранит приложение), подсказки по вводу с выделенным совпадением, ↖ —
  подставить и дописать; `SearchSuggestionRowSkeleton`, пока подсказки грузятся.
- **3.5.1** — подпись подсказки поиска в две строки (на крупном шрифте расстояние больше не
  обрезается); снапшот формы показывает время вместо даты, чтобы не зависеть от формата даты.
- **3.6.0** — аудит, раунд 5: `ItemRow` + `MetaLine` (строка предмета приложения: значок,
  заголовок, факты через «·», аксессуар; стили `.standard` и `.large`), `PendingItemCard`
  (карточка «ждёт отправки» с «Повторить» и «Удалить»), публичная `CurrencyRow`.
- **3.7.0** — `AppColors.Palette`: 13 глубоких оттенков для того, что рисуется поверх карты или
  фото (значки с белым символом, линии, зоны), `Color` и `UIColor`, одинаковые в обеих темах
  (палитра карты Dalada).
- **4.0.0** — удалено последнее устаревшее имя, `SectionHeader.Style.list` (с 3.2.0 это
  `.compact`); внешний вид не меняется ([migration-4.0.md](migration-4.0.md)).
- **4.1.0** — раунд 3 (решение владельца): `RatingSummary` (сводка оценок из Dalada),
  `LoadMoreFooter` + `.onReachEnd` (низ списка, который грузится страницами: скелетоны,
  «Повторить», конец), счётчик символов `limit:` у `MessageComposer` и `FormTextField` (с 80%
  лимита).

Для 1.6.0–1.7.0 смотрели и на дизайн-систему TUI Т-Банка (Figma): как референс устройства токенов
и списка состояний, а не как образец внешнего вида. Вид остаётся своим: Liquid Glass, Inter,
системные цвета iOS.

## Кандидаты на следующие раунды

С октября 2026 правило «двух потребителей» отменено (решение владельца): в DesignKit идёт любой
компонент, который можно сделать общим, с нейтральным именем и API, даже если он нужен одному
приложению. Кандидаты 1–5 прошлого раунда (календарь, запрос разрешения, онбординг, таймлайн,
теги) вошли в 0.7.0.

1. ~~**Роли поверхностей** в `AppColors`~~ — сделано в 1.6.0 (`AppColors.Background`: `base`,
   `baseAlt`, `elevation1–3`, `neutral1–2`, `fill`). С 1.15.0 все компоненты берут `Background.*`
   и `Text.*`.
2. ~~**Поиск с подсказками**~~ — сделано в 3.5.0 (решение владельца): `.dsSearchSuggestions`
   рисует недавние запросы и подсказки в системном списке под `.searchable`, поиск остаётся
   системным. В Tenra — История, привязка платежей, подкатегории; в Dalada — места и люди.
3. ~~**Фото по ссылке со скелетоном**~~ — сделано в 3.1.0 (решение владельца): `RemotePhoto`
   грузит фото через хук `DesignKitPhotoLoader` (кэш и подписанные ссылки остаются в приложении),
   пока грузится — `RemotePhotoSkeleton`, затем фото проявляется. В Dalada это все фото места,
   отчёта, улова и профиля вместо спиннера.
4. ~~**Один вид строки со слайдером**~~ — сделано в 3.1.0 (решение владельца): радиус зоны
   приватности в Dalada — `SliderRow`, как в Tenra.
5. ~~**Одна строка с суммой**~~ — сделано в 2.1.0 (`AmountRow`, решение владельца). `BalanceRow`, `BreakdownRow`, `InsightEntityRow` и `ProgressRingRow`
   устроены одинаково: слева иконка (или кольцо), заголовок с подзаголовком, справа сумма с
   подписью или долей, все на `UniversalRow(.info)`. Их можно свести к одной `AmountRow` со
   слотом слева и видом подписи справа (подпись, доля, ничего), оставив старые имена тонкими
   обёртками. Пиксели должны совпасть (их держат снапшоты); затрагивает списки Tenra, решение
   владельца. Строки настроек (`NavigationSettingsRow`, `ToggleSettingsRow`, `ActionSettingsRow`,
   `MenuPickerRow`, `DatePickerRow`, `CheckmarkRow`) уже тонкие обёртки `UniversalRow(.settings)`
   по 60–100 строк, как отдельные `Toggle`, `Picker`, `DatePicker` и `NavigationLink` в SwiftUI;
   сводить их в одну не нужно.

### Раунд 3 (октябрь 2026)

Сверка с M3, Fluent, Carbon, Polaris и Atlassian после 4.0.0: чего у всех есть, а у DesignKit
нет, и что приложения собирают руками. Три кандидата, все сделаны в 4.1.0 (решение владельца):

6. ~~**Сводка оценок**~~ — `RatingSummary`: средняя, звёзды, число отзывов и полоски 5★–1★ в
   карточке. Dalada рисовала её сама (`ReviewSummaryView`).
7. ~~**Дозагрузка списка**~~ — `LoadMoreFooter(state:onLoad:placeholder:)` и
   `.onReachEnd(of:in:threshold:)`. Шесть экранов Dalada подгружали страницы без индикатора и
   без «Повторить», история Tenra — с голым `ProgressView()`.
8. ~~**Счётчик символов**~~ — `limit:` у `MessageComposer` и `FormTextField`: «980/1000» с 80%
   лимита, красный за ним, отправка выключена. У комментариев Dalada лимит 1000 был не виден.

Не кандидаты: поле пароля с «показать» (есть только на экране входа Dalada, который остаётся в
приложении), числовой бейдж на иконке (`.badge` iOS, приложениям не нужен), таблица данных (на
телефоне — список).

### Из приложений (октябрь 2026)

После того как Dalada взяла свою часть [adoption.md](adoption.md), её сессия заметила два
пробела. Оба сделаны в 5.5.0 (решение владельца): `Tooltip(arrowAlignment:)` и хвост
`.spotlight` над целью у края экрана, `AvatarGroup(_:avatar:)` со слотом для аватара приложения
(как у `PersonRow`; фото Dalada грузит своим `AvatarStore`, поэтому ссылка через `RemotePhoto` не
подошла бы).

9. ~~**Хвост `Tooltip` не по центру.**~~ Хвост всегда в середине пузыря, поэтому подсказку нельзя
   навести на кнопку в углу экрана: пузырь уходит за край. Dalada взяла `.spotlight`, который
   прижимает пузырь к краю. Решение: выравнивание хвоста (leading / center / trailing) или
   пузырь, который сам сдвигается от края экрана, а хвост остаётся на цели.
10. ~~**Фото в `AvatarGroup`.**~~ Группа принимает только имена и рисует инициалы, хотя у `Avatar`
    есть `image:`, а у людей в Dalada есть фото. Решение: группа из элементов с именем и
    картинкой (или ссылкой через `RemotePhoto`), инициалы, пока фото нет.

### Раунд 4: Astryx (Meta), ноябрь 2026

[Astryx](https://astryx.atmeta.com/) — открытая дизайн-система Meta (бета 0.7.x, React 19 и
StyleX, 180+ компонентов по их счёту, восемь лет внутри Meta и 13 000 приложений). Это веб с
адаптацией под касание, поэтому половина её компонентов нам не нужна (таблицы, сайдбары,
мега-меню, палитра команд). Интересна она тремя вещами, которых у систем выше не было: тема
как генератор (палитра из seed-цвета, шкалы шрифта, скруглений и движения из двух-трёх чисел,
адаптации под ширину, указатель, контраст и Reduce Motion), документация для агентов (CLI с
JSON: `component Button` печатает API, правила и темизацию; `init` кладёт памятку в AGENTS.md
приложения; `upgrade --from X --apply` прогоняет кодмоды; `doctor`, `gap-report`) и около 50
шаблонов экранов. Смотрели сайт, справку по токенам, темам, движению и CLI, заметки 0.7.0.

**Где DesignKit сильнее.** Нативный iOS 26 (Liquid Glass, Dynamic Type, анимации SF Symbols);
скелетон у каждого компонента с данными (у Astryx один примитив `Skeleton`); снапшот-тесты в
светлой и тёмной теме и крупном шрифте; CI собирает оба приложения на каждом пуше, приложения
сами поднимают версию; бейджи Gallery сверяются с кодом приложений; предметные компоненты
(суммы, графики периодов, датчики), эффекты на Metal, персонаж ассистента.

Кандидаты (P1 сначала). Владелец одобрил план целиком («все по порядку»); P1 и P2 сделаны в 8.9.0, кроме кодмодов на будущие мажоры (движок и правила 7.0 и 8.0 есть) и списка действий ассистента (ждёт, когда ассистент Tenra станет его показывать). P3 — по запросу приложений.

#### Основы и доступность

11. ~~**P1. Цвет текста статуса с контрастом AA.**~~ Сделано в 8.9.0: `AppColors.readable`, `Status.*Text`, `ContrastTests`; белый на индиго Tenra в тёмной теме (3,5:1) и на зелёном Dalada, цвет дохода (2,75:1) решены в 8.10.0 по решению владельца: `AppColors.accentFill` под белым текстом, `AppColors.incomeText`. У Astryx у статуса отдельные роли: заливка
    (`--color-warning`), текст (`--color-text-warning`, темнее), текст на заливке
    (`--color-on-warning`), текст на бледной подложке (`--color-on-warning-muted`), иконка и
    рамка, и контраст AA проверен во всех темах. У нас текст статуса того же системного цвета,
    что и заливка. Посчитано по WCAG для светлой темы: оранжевый и зелёный текст на своей
    `…Pale` подложке 2,0:1, красный 3,0:1, синий 3,4:1; белый на залитом оранжевом и зелёном
    2,2:1; `AppColors.income` на белом 2,75:1 (нужно 4,5:1 для обычного текста и 3:1 для
    крупного). В тёмной теме всё проходит. Решение: `AppColors.Status.<статус>Text` (темнее в
    светлой теме, как системные цвета при «Увеличении контраста») и `on<Статус>` для текста на
    заливке; их берут `Badge`, `TrendBadge`, `StatusBanner`, `InlineStatusText`,
    `RecommendationBox`. И тест `ContrastTests`: пары «текст / фон» из токенов в обеих темах и
    с акцентами Tenra и Dalada. Изменение видно (Changed); цвет дохода решается отдельно.
12. ~~**P2. Объявления VoiceOver.**~~ Сделано в 8.9.0 (`AccessibilityAnnouncer`, `.voiceOverAnnouncement`). Astryx 0.7: баннер молчит, объявляет действие, которое
    закончилось (`useAnnounce`). У нас VoiceOver объявляет только выбор на графике;
    `MessageBanner` (временное сообщение, незрячий его пропустит), ошибка отправки
    `MessageBubble` и `MessageComposer`, ошибка `LoadMoreFooter`, `PendingItemCard` молчат.
    Решение: `AccessibilityAnnouncer.announce(_:)` в `DesignSupport` и объявление в них.
13. ~~**P3. Палитра данных.**~~ Сделано в 8.27.0: `AppColors.Data.categorical(_:)` (восемь серий в
    фиксированном порядке, проверенном на дальтонизм в обеих темах; девятая — `neutral`),
    `sequential(_:step:of:)`, `neutral`; docs/charts.md, «Colours for data». Astryx: 10 категориальных цветов серий в фиксированном порядке,
    9 последовательных шкал по 5 ступеней, нейтральный для осей и опорных линий, одна группа
    токенов для графиков и тем. У нас цвет серии передаёт вызывающий (`ChartColoring`),
    `CalendarHeatmap` берёт пять ступеней прозрачности одного цвета, категории берут
    `CategoryColors`, карта `AppColors.Palette`; набора для нескольких серий по порядку нет.
    Решение: `AppColors.Data` (`categorical(_:)`, `sequential(_:step:)`, `neutral`).
14. ~~**P3. Движение ухода.**~~ Сделано в 8.27.0: `AppAnimation.exit` (0,2 с, ускоряется, без
    отскока), `MotionBudget.exit`, `.transition(.quickExit(.riseIn))`; docs/motion.md, «Leaving». У Astryx своя кривая и длительность ухода (`--ease-exit`, 175 мс,
    ускоряется, без отскока) и правило: подсказка и меню исчезают сразу, уход повторяет путь
    входа. У нас пружины по назначению и бюджеты, ухода среди них нет. Решение: `AppMotion.exit`
    и раздел в motion.md.
15. ~~**P3. Отступы растут с Dynamic Type.**~~ Сделано в 8.26.0: `.scaledPadding`, строки и `cardContentPadding()` сверху и снизу, до 1,5 раза. В Astryx 0.7 отступы в rem растут с размером шрифта.
    У нас на AX-размерах строки и карточки встают в столбик (1.3.0), а отступы и плашки иконок
    фиксированы (`@ScaledMetric` в 9 местах). Решение: масштабируемые вертикальные отступы в
    `RowConfiguration` и у карточек; разницу покажут снапшоты крупного шрифта.

#### Компоненты (у Astryx есть, телефону подходит, у нас нет)

16. ~~**P2. `InfoTip`.**~~ Сделано в 8.9.0. Значок ⓘ рядом с подписью показателя, по нажатию поповер с пояснением
    («Скользящее среднее за 30 дней»). Наш `Tooltip` — пузырь у цели (сумма столбца,
    `.spotlight`), пояснения к метрикам приложения рисуют сами. Tenra: финансовое здоровье,
    инсайты, прогнозы; Dalada: сложность, рейтинг. На `.popover` с
    `presentationCompactAdaptation(.popover)` и видом `Tooltip`.
17. ~~**P2. `RelativeTime`.**~~ Сделано в 8.9.0 (и `Formatting.dayTitle`). «5 мин назад», «вчера в 14:20», обновляется само (`TimelineView`),
    полная дата для VoiceOver; и прошедшее время («1 ч 02 мин»), как `Timestamp` и `Timer`
    у Astryx. В `Formatting` относительного времени нет. Dalada: комментарии, обсуждения,
    отзывы, `LiveSessionBar`; Tenra: история, бэкапы. День через хук `DesignKitDateFormat`.
18. ~~**P2. Выбор из длинного списка с поиском и «Создать».**~~ Сделано в 8.9.0: `SearchablePicker`. Astryx `MultiSelector(hasSearch,
    hasCreate)`: поиск по вариантам, один или несколько, строка «Создать „…“», если ничего не
    нашлось. У нас `ChipPicker` без поиска и `TagInput` для свободных тегов, длинные списки
    (категории и подкатегории Tenra, снаряжение и места Dalada) приложения собирают из
    `UniversalRow(accessory: .checkmark)` сами. Решение: `SearchablePicker` (шторка: поиск,
    строки с отметкой, «Создать», один или несколько).
19. ~~**P2. Переписка ассистента.**~~ Сделано в 8.9.0: `MessageBubble(markdown:time:status:)`, `ConversationDivider`, `ArticleBody.Block.parse(markdown:)`; список действий ассистента — `ActionLog` в 8.27.0. У Astryx раздел Chat: системная строка (дата, «думает…»,
    событие), метаданные под сообщением (время, доставлено, ошибка), свёрнутый список действий
    агента со статусом и временем (`ChatToolCalls`), Markdown в ответе. У нас `MessageBubble`
    (текст, ошибка с «Повторить»), `TypingIndicator`, `StreamingText`, `SuggestionChips`,
    `MessageComposer`. Решение: `MessageBubble(markdown:)` на стилях `ArticleBody` (списки,
    жирный, ссылки), строка времени и статуса, `ConversationDivider`; список действий — если
    ассистент Tenra показывает, что сделал.
20. ~~**P3. По мелочи.**~~ Сделано: `ExpandableSection` и `FormSection(isExpanded:)` в 8.25.0
    (секция «Дополнительно»; системный `DisclosureGroup` обрезает свечение стеклянной
    карточки); в 8.27.0 `ChipFlow(maxRows:)` с чипом «+N», `.messageBanner(_:type:)` поверх открытой
    шторки (у Astryx тосты остаются над диалогами), `Avatar(status:)` с точкой статуса.

#### Документация и Gallery

21. ~~**P2. «Как надо / как не надо» и анатомия на странице компонента.**~~ «Do and don't» сделано в 8.9.0 (`ComponentPage(dos:donts:)`, двенадцать страниц), анатомия в 8.27.0 (`ComponentPage(anatomy:)`, 25 составных карточек и строк). У Astryx у каждого
    компонента таблица Do / Don't и анатомия (части и что в них). У нас правила разбросаны по
    design-system.md (3000 строк) и деревьям решений, на странице Gallery пара строк «Usage».
    Решение: `ComponentPage(dos:donts:)` и анатомия у составных карточек и строк, из одного
    источника со справкой п. 22.
22. ~~**P2. Справка на компонент для агентов.**~~ Сделано в 8.9.0: docs/components.md и docs/components.json из Gallery и исходников, CI следит за свежестью; DocC — не нужен, пока хватает этого. У Astryx справка компонента — типизированный файл
    рядом с кодом, CLI отдаёт её одним вызовом. Сессии Tenra и Dalada читают design-system.md
    целиком или ищут grep'ом. Решение: CI генерирует `docs/components/<Name>.md` (публичные
    `init` из symbol graph, раздел, версия, приложения, стили, состояния, скелетон, правила) и
    индекс `docs/components.json`; заодно DocC-справка по API.
23. ~~**P3. Код текущей конфигурации**~~ Сделано в 8.22.3: `ComponentPage(code:)` с «Copy» и
    кейсами (`cases:`) на 40 самых используемых страницах, справка по параметрам на всех
    (docs/gallery-structure.md). (у Astryx у примера код и Playground): вызов SwiftUI с
    выбранными параметрами и «Копировать».
24. ~~**P3. Паттерны экранов в Gallery.**~~ Сделано в 8.17.4: раздел «Patterns» (настройки,
    деталь с героем, `CardList` с загрузкой, пустым и ошибкой, дашборд, переписка, шторка
    редактирования, онбординг; docs/gallery-structure.md). Экраны остаются в приложениях, а
    раздел показывает, что компоненты складываются; §4 design-system.md описывал их только
    текстом.

#### Процесс и инструменты

25. ~~**P1. Общий линтер для приложений**~~ Сделано в 8.9.0: `scripts/designkit_lint.py` (на коде обоих приложений даёт то же, что их скрипты); перейти на него — шаг приложений (docs/adoption.md). (у Astryx `doctor` и проверки сборки темы). Правила
    из ревью владельца живут в документации и в своём `section_rows_lint.py` каждого
    приложения. Решение: `scripts/designkit_lint.py` здесь, приложения запускают версию из
    своего тега в CI: цвета и шрифты через токены, символ через `Icon` (7.0.0, с исключениями),
    без `.swipeActions` (8.0.0), без пружин числами (`AppMotion`), строки секций с отступом и
    `.rowDividerInset` (перенос `section_rows_lint.py`), устаревшие имена. Новое правило —
    одна правка вместо двух.
26. ~~**P2. Кодмоды для мажорных версий**~~ Сделано в 8.9.0: `scripts/migrate.py` и `scripts/migrations/` (7.0.0, 8.0.0); у следующего мажора свой файл правил. (у Astryx `upgrade --from X --apply` переписывает, что
    может, и оставляет TODO, где решает человек; заметки делят изменения на «кодмод / вручную /
    посмотреть»). Решение: `scripts/migrate.py --from 8 --to 9 <приложение>` по таблицам
    migration-X.md, с `// TODO(DesignKit 9.0)` там, где нужен выбор, и такие же пометки в
    разделе Migration.
27. ~~**P2. Памятка агента в приложении**~~ Сделано в 8.9.0: docs/agents.md и `scripts/sync_agents_block.py`; вызвать его в `designkit.yml` — шаг приложений. (у Astryx `init` пишет управляемый блок в AGENTS.md
    приложения). Таблица «что нужно экрану → компонент» живёт в CLAUDE.md Dalada и в
    design-system.md Tenra и отстаёт от версий. Решение: `docs/agents.md` (правила и таблица),
    workflow «DesignKit update» в приложении вставляет её управляемым блоком при подъёме версии.
28. ~~**P3. Запрос компонента**~~ Сделано в 8.17.4: шаблон issue «Component request»
    (`.github/ISSUE_TEMPLATE/component-request.yml`: приложение, экран, что нужно человеку, что
    приложение рисует сейчас, какие компоненты близки, скриншот). (у Astryx `gap-report`.)

**Не берём.** Веб: таблицы, дерево, пагинация, хлебные крошки, сайдбар, верхнее и мега-меню,
палитра команд, hover card, `Kbd`, ручки размера, редактор форматированного текста, блок
кода. Системное на iOS: диалог, поповер, шторка, меню, дата и время, слайдер, спиннер.
Свайп-действия строк (Astryx добавил их в 0.7, DesignKit убрал в 8.0.0 решением владельца:
долгое нажатие и панель инструментов). Темы пакетами и генератор тем: у DesignKit одна
внешность на три приложения, тема — акцент (`DesignKitTheme.accent`) и поверхности
(`DesignKitTheme.surface`, 8.12.0), и Gallery уже переключает Tenra, Dalada и Platina.

**Порядок.** Задуман как 8.9.0, 8.10.0 и 8.11.0; одна ветка выходит одним тегом, поэтому всё вошло в 8.9.0. Остальное: 15 сделан в 8.26.0, 13, 14 и 20 в 8.27.0; 24 и 28 сделаны в 8.17.4, 23 в 8.22.3.

### Раунд 5: iOS 27 SDK и HIG, декабрь 2026

С чем сверяли: что нового для интерфейса в iOS 27 SDK (сессии WWDC26 «What's new in SwiftUI»,
«Dive into lazy stacks and scrolling», «Compose advanced graphics effects», «Design intuitive search
experiences», «Communicate your brand identity on iOS», руководство «What's new in Design»),
изменения Liquid Glass в iOS 27 и то, что ломается при сборке с iOS 27 SDK. Код DesignKit — на
9.2.1, код Tenra, Dalada и Platina — их `main` на 2026-12-14 (все три на 9.2.0); как приложения
используют компоненты — [adoption.md](adoption.md), раздел «December 2026».

**Что в iOS 27 важно для дизайн-системы.**

- *Liquid Glass второй версии* приходит сам при сборке с iOS 27 SDK: стекло сильнее размывает
  сложный фон, у него тёмный край и ярче блик; в Настройках ползунок от прозрачного до
  тонированного (вместо Clear / Tinted iOS 26); под плавающими барами при прокрутке — ровная
  подложка. Учитывает Reduce Transparency и Increase Contrast.
- *iPhone-приложения меняют размер*: собранное с iOS 27 SDK iPhone-приложение на iPad и в
  iPhone Mirroring больше не идёт в режиме совместимости, а живёт в окне любой ширины; idiom при
  этом остаётся `.phone`, ориентация — пожелание. Tenra и Dalada — только iPhone
  (`TARGETED_DEVICE_FAMILY = 1`), и их TestFlight-сборки уже идут с Xcode 27 (REL-7).
- *Тулбары*: `.toolbarMinimizeBehavior(.onScrollDown, for: .navigationBar)` (бар уходит при
  прокрутке вниз), `.visibilityPriority(_:)`, `ToolbarOverflowMenu`, место `.topBarPinnedTrailing`;
  `Tab(role: .prominent)`.
- *Переходы и списки*: `.navigationTransition(.crossFade)` рядом с `.zoom`;
  `.reorderContainer(for:)` и `.reorderable()` — перетаскивание в любом контейнере, не только в
  `List`; `.swipeActionsContainer()` (у DesignKit есть обёртка, но свайпы убраны в 8.0.0).
- *Прочее*: `AsyncImage` кэширует по умолчанию и берёт `URLRequest`; `alert(_:item:)`,
  `confirmationDialog(_:item:)`; `@State` стал макросом (DesignKit уже собирается Xcode 27 в CI);
  WidgetKit — виджеты настраиваются через App Intents; App Intents — View Annotations (вид
  связывается с сущностью, и Siri действует над тем, что на экране); SF Symbols 8 (7000+ символов,
  выравнивание по тексту); Icon Composer 2 (преломление и блики слоёв иконки).

**Где DesignKit уже совпадает с HIG.** Сессия о бренде: цвет бренда в контенте, а не в заливке
баров; акцент скупо, для смысла (действие, статус, выбор); свои шрифты с Dynamic Type и переносом
вместо обрезки; системные компоненты для обычных задач. Это правила DesignKit с 2.0.0 (акцент
через `DesignKitTheme.accent`, бары системные, `.softScrollEdges()`, Inter с Dynamic Type). Сессия
о поиске: недавние запросы в поле при фокусе с удалением по одному и всех, подсказки с выделением
набранного — это `.dsSearchSuggestions` (3.5.0).

Кандидаты (P1 сначала). Владелец взял P1 (2026-12-14): 29, 30 и 32 сделаны (9.3.0), 31 — в
работе «вау»-UI; P2 и P3 остаются кандидатами до его выбора.

#### P1: iOS 27 меняет то, что уже работает

29. ~~**P1. Карточки на стекле iOS 27 (проверка на устройстве).**~~ Проверено владельцем
    2026-12-15 на сборках 9.3.0 и 9.4.0: всё в порядке, правок не нужно. `cardStyle()` под
    `SurfaceStyle.glass` рисует `glassEffect(.regular)` *за* содержимым (3.0.0), `filterChipStyle()`
    — интерактивное стекло. Не проверено: как они выглядят с тёмным краем и бликом второй
    версии, на обоих концах ползунка прозрачности, с Reduce Transparency и Increase Contrast, и
    читается ли текст карточки на «самом прозрачном». CI не умеет iOS 27 (нет симулятора), поэтому —
    TestFlight-сборка Gallery на устройстве, пресет Tenra (стекло), четыре положения настроек;
    итог — запись в gotchas.md и, если нужно, правка `CardSurface`. Затрагивает Tenra (стекло);
    Dalada и Platina — на `.fill`.
30. ~~**P1. Компоненты в окне любой ширины.**~~ Сделано в 9.3.0: `RefreshIndicator` ищет
    островок, только когда окно занимает весь экран iPhone; остальное уже держит ширину (Platina
    на iPad). Снапшоты на широкой ширине не сделать: окно снапшота должно уместиться в экран
    симулятора iPhone, поэтому ширины смотрят на canvas Gallery. `.readableWidth()` для Tenra и
    Dalada — в adoption.md. На iOS 27 Tenra и Dalada окажутся на iPad в окне
    шириной от телефонной до полной, без колонки для чтения (`.readableWidth()` есть только у
    Platina). В DesignKit `RefreshIndicator` решает по `userInterfaceIdiom == .phone` — на iOS 27
    это уже не размер. Решение: убрать решения по idiom (размер окна и size class вместо них),
    проверить карусели, `SnapCardPicker`, шторки и героев на ширинах 320–1366 pt (canvas Gallery
    переключает ширину), снапшоты на широкой ширине для героев и каруселей; приложениям —
    предложение `.readableWidth()` на корневых экранах (adoption.md).
31. **P1. Zoom-переход из карточек и строк.** Делается в волне 1 «вау»-UI (`.zoomSource`,
    `.zoomDestination`). HIG (сессия о бренде): движение должно идти от
    того, на что нажали. Zoom-переход есть только в Tenra (15 файлов), у Dalada и Platina — ни
    одного. В DesignKit источник перехода принимают лишь `ProgressRingTile`, `AmountRow` и
    `TransactionRow` (`transitionSourceID:`). Решение: тот же параметр у компонентов, которые
    открывают экран — `ThumbnailRow`, `ThumbnailCard`, `PersonRow`, `ItemRow`, `StatTile`,
    `HoldingCard`, `PhotoTile` / `PhotoGrid` (в `PhotoViewer`); раздел в motion.md (zoom для
    объекта, `.crossFade` iOS 27 там, где объекта нет) и паттерн в Gallery. Дёшево и заметно:
    место → экран места в Dalada, игра → экран игры в Platina.
32. ~~**P1. Перетаскивание в `CardList` на iOS 27.**~~ Сделано в 9.3.0 (`SystemReorderContainer`;
    только в режиме `.reordering`: в бетах iOS 27.0 элемент с контекстным меню падал). `CardList(.reordering)` тащит через
    `onDrag` / `onDrop` (8.0.0): без системного подъёма, автопрокрутки у края и тактильного
    отклика. Решение: на iOS 27 — `.reorderContainer(for:)` и `.reorderable()`, на iOS 26 —
    как сейчас (за `#if compiler(>=6.4)` и `#available(iOS 27, *)`, как
    `swipeActionsContainerIfAvailable()`); VoiceOver «выше / ниже» остаётся.

#### P2: новое в iOS 27, что стоит дать приложениям одним способом

33. **P2. Тулбары iOS 27.** `toolbarMinimizeBehavior(.onScrollDown)` для длинного чтения
    (`ArticleBody` — гайды Dalada и прохождения Platina, ответы ассистента), `visibilityPriority`
    и `ToolbarOverflowMenu` для экранов со многими действиями в окне любой ширины. Решение: обёртки
    с проверкой доступности в `DesignSupport` (один вид, как `.softScrollEdges()`), правило в
    design-system.md, показ в паттерне Article.
34. **P2. Виджеты и Live Activities.** Виджеты есть у всех трёх приложений, Live Activities — у
    Dalada и Platina, а DesignKit для них ничего не даёт: `TripLiveActivity` Dalada держит 16
    сырых значений в базе линтера, у Platina — свой вид. Решение: строительные блоки на токенах —
    показатель и прогресс для виджета, раскладки Live Activity (экран блокировки, Dynamic Island:
    compact, minimal, expanded) с акцентом приложения; страница Gallery с рамкой виджета.
    WidgetKit iOS 27 (настройка через App Intents) — после этого.
35. **P2. Шапка профиля.** `ProfileHeader` у Dalada и у Platina свой: аватар, имя, строка под
    ним и полоса уровня (Platina), без скелетона. В Gallery есть паттерн Profile, а компонента нет.
    Решение: `ProfileHeader(name:subtitle:avatar:progress:actions:)` со скелетоном; приложения
    заменяют свои тонким переходником.
36. **P2. Поиск по HIG iOS 27.** Сессия о поиске: «ничего не найдено» показывает запрос (видно
    опечатку), отдельная вкладка поиска для приложений с таб-баром. У `EmptyState` нет пресета
    поиска. Решение: `EmptyState.noResults(query:)` и строки о `Tab(role: .search)` и месте поля
    в design-system.md.

#### P3: по запросу или уборка

37. **P3. `.formCardStyle()`.** Ни одно приложение его не вызывает, и он не следует
    `SurfaceStyle`. Решение: deprecated с указанием на `cardStyle()`, удалить в 10.0.0.
38. **P3. View Annotations (App Intents).** Строка или карточка сущности могла бы передавать
    аннотацию, чтобы Siri действовала над тем, что на экране. Ждёт приложения, которое это
    захочет; модификатор ставится на компонент снаружи и без DesignKit.
39. **P3. Подгрузка в ленивых стеках.** iOS 27 подгружает подвиды заранее для плавной
    прокрутки (сессия о ленивых стеках). Проверить `CardList`, `PhotoGrid` и ленты с
    `.onReachEnd` на длинных списках по профилю Instruments; менять, только если видно.

**Не берём.** Документы (`ReadableDocument`, `DocumentGroupLaunchScene`): у приложений их нет.
`AsyncImage(request:)`: фото идут через `RemotePhoto` и хук `DesignKitPhotoLoader`, кэш у
приложений свой. SF Symbols 8: по умолчанию иконки Phosphor (9.0.0), Apple-символы остались
только в исключениях. Icon Composer 2: иконки приложений — работа приложений. `alert(_:item:)`,
`@State`-макрос, `appearsActive`: системное, обёртка не нужна.
