# Command: create-foundation

**Entry point:** `lib/src/commands/create_foundation.dart` → `createFoundation({dir})`
**Runner:** `CreateFoundationCommand` — option `--dir=<path>` (default `resolvePackagesDir()`: `foundation.dir`, else `foundation`)

## Usage

```bash
clean-helper create-foundation
clean-helper create-foundation --dir=shared/libs
```

Run from the workspace root. It's idempotent: a package whose folder already has a `pubspec.yaml` isn't regenerated.

## Behaviour

- **Doesn't call `ensurePubspec()`**: packages are created relative to the current directory (typically the monorepo root), and `ensurePubspec()` would switch into an app first. It checks for `pubspec.yaml` itself and calls `loadPackageConfigs()` directly.
- `dir` is trimmed of a leading `./` and trailing `/`; empty means `resolvePackagesDir()`.
- Resolves the packages with `resolveUtilsPackage()`, `resolveLocalizationPackage()`, `resolveRouterPackage()`, `resolveThemePackage()`, `resolveOpenSourceLicensesPackage()` and `resolveSlangSettings()`. Defaults use the current pubspec's `name` (`open_source_licenses` doesn't). **`create` is ignored.**
- Also creates the network package (`generateNetworkPackage`, with `graphql: networkGraphqlConfig`) when `foundation.network` is configured.
- Generates the missing packages with the same helpers as `init`, each with `parentDir: dir`: `generateCleanRouterPackage`, `generateThemePackage`, `generateLocalizationPackage`, `generateUtilsPackage` (`moduleName: resolveUtilsModuleName(utils)`), `generateOpenSourceLicensesPackage`.
- Then, for every package found under `dir` (created now or by an earlier, possibly interrupted run): `writeAnalysisOptions('analysis_options.yaml', full rules)` (replaced unless `overwrite_analysis_options: false`); `writePackageAnalysisOptions` points every package's `analysis_options.yaml` at it (same rule); `addPackagesWorkspace(['<dir>/<name>', …])`, which also warns about stale `workspace:` entries; `addCleanHelperDependency()` (only now, because pub can't resolve while `workspace:` lists packages that don't exist yet); `runFlutterPubGet()`; `runSlang(localization, parentDir: dir)`; `runBuildRunner` in the utils, open-source licenses and network packages; `sortPubspecDeps` for all but the router; `runDartFormat()`. So rerunning after a failure finishes the setup.
- It doesn't add the packages as dependencies of any app. `init` does that, without `path:`.
