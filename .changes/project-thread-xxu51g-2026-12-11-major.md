---
bump: major
version: 9.0.0
---
A major release: Phosphor is the default icon set, and the names deprecated in 8.0.0 and 8.21.0 are gone. Tenra, Dalada and Platina already draw Phosphor and use none of the removed names, so their code moves without changes; an app that has not moved runs `scripts/migrate.py --from <its version> --to 9.0.0` ([docs/migration-9.0.md](docs/migration-9.0.md)).

### Changed
- `DesignKitTheme.symbols` is `.phosphor` by default (`.apple` before). A target that links the `DesignKitPhosphor` product draws Phosphor's pair for every symbol DesignKit draws by name; one that does not link it draws Apple's symbols, as before, and a debug build says so once. `.apple` stays a choice.
- `designkit_lint.py tokens`: `system-symbol` (a symbol handed to the system by name) and `system-refreshable` (`.refreshable`) are errors, no longer warnings. `system-symbol` also sees `systemImage:` in `Picker`, `ControlGroup` and `MenuBarExtra`, and `SwiftUI.Image(systemName:)`.
- `PhotoStrip`'s remove button under Phosphor: a dark disc under Phosphor's one-layer x-circle, so the cross reads over a light photo as Apple's two-layer symbol does.

### Removed
- `AppColors.textPrimary`, `textSecondary`, `textTertiary`, `staticWhite`, `destructive`, `success`, `warning`, `planned`, `bgBase`, `bgCard`, `bgMuted`, `income`, `incomeText`, `expense` and `transfer`.
- `AppColors.Background.base`, `elevation1`, `elevation2`, `elevation3`, `neutral1`, `neutral2` and `fill`.
- `SurfaceStyle.neutral1` and `neutral2`, `SurfaceNeutral`, `.surfaceNeutral1` and `.surfaceNeutral2`.
- `CategoryColors`.
- `ManagementMode`.

### Migration
- Run `python3 <DesignKit>/scripts/migrate.py --from <your version> --to 9.0.0 --source <App>` (dry), then with `--apply`. It moves the colour names to their roles, `.refreshable` to `.dsRefreshable` and the symbol calls to `Image(symbol:)` / `Label(_:symbol:)`, and leaves a TODO where a person decides (finance colours, `SurfaceNeutral`, a call with no `symbol:` form).
- Link `DesignKitPhosphor` in the app and each extension that shows symbols, or set `DesignKitTheme.symbols = .apple` in each entry point to keep Apple's.
- `ManagementMode` → `CardList` with `CardListMode` and `.cardListToolbar`.

```swift
// 8.x
Text(title).foregroundStyle(AppColors.textSecondary)
Image(systemName: "gearshape")
List { rows }.refreshable { await load() }

// 9.0
Text(title).foregroundStyle(AppColors.Text.secondary)
Image(symbol: "gearshape")
List { rows }.dsRefreshable { await load() }
```

### Gallery and tooling
- `scripts/migrate.py`: a rules file can `include` another; 9.0.0 includes `symbols`. The `symbols` rules leave `Tab(…, role:)`, `Menu(…) primaryAction:`, `Toggle(…, sources:)`, `Image(systemName:variableValue:)` and `UIImage(systemName:compatibleWith:)` as they are, with a TODO, instead of writing code that does not compile.
- The Gallery opens in Phosphor, as Tenra's preset says (it opened in Apple's symbols until a preset was picked). Its Icons page draws its search field and Close button through the symbol API.
- Snapshot references stay in Apple's symbols (`assertComponentSnapshot(symbols:)`, `.apple` by default); `SymbolSetSnapshotTests` and `PhosphorSnapshotTests` show Phosphor.
