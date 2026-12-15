# Project Overview

`clean_helper` is a Dart CLI (`clean-helper`) that scaffolds Flutter apps in Clean Architecture and generates features, repositories, entities and the network layer in a consistent shape. It runs against a **target Flutter project**: every path it writes is relative to that project, never to this repo.

Read next:

| File | For |
|---|---|
| `agent_rules.md` | Hard rules — read before changing anything |
| `conventions.md` | How the code is organised, and why |
| `structure.md` | Where every file in this repo lives |
| `architecture.md` | What the generated Flutter project looks like |
| `extending.md` | Recipes: new command, template, config key |
| `commands/<command>.md` | Per-command behaviour and implementation notes |

---

## Commands

| Command | Entry point | Summary |
|---|---|---|
| `init` | `runInit({withNetwork, withDi, withTools})` (async; network and home DI by default) | Full scaffold of a new Flutter project; `-n` / `-d` skip network / home DI, `-t` adds `tools/` |
| `bootstrap` | `runBootstrapCommand()` (async) | `fvm use` → pub get → slang → build_runner |
| `add-feature <name>` | `addFeature(args, {withDi, runBuildRunnerAfter})` | Feature routes, router, navigation, bloc, page |
| `add-repo <feature> <name>` | `addRepo(args, {runBuildRunnerAfter, noDataSource, rest, gql, addSample})` | Data + domain layer for a repository; REST or GraphQL datasource |
| `add-entity <scope> <name> [folder]` | `addEntity(args, {runBuildRunnerAfter})` | Entity + freezed model |
| `add-network-module` | `addNetworkModule({runBuildRunnerAfter})` | Create the network package and wire the app to it |
| `remove-feature <name>` | `removeFeature(args, {runBuildRunnerAfter})` | Delete a feature, unregister its router |
| `regenerate-router` | `regenerateRouter()` | Rebuild `<app>_router_module.dart` from disk |
| `build-runner [build\|clean]` | `runBuildRunnerCommand(args)` | Run build_runner |
| `generate-localizations` | `runGenerateLocalizationsCommand()` | Run slang in `foundation/<localization>` |
| `generate-tools [--overwrite]` | `generateTools(overwrite:)` | `tools/` scripts |
| `list-mono-repo-apps` | `listMonoRepoApps()` | Print monorepo apps and resolved config |
| `create-foundation [--dir]` | `createFoundation(dir:)` | Create the configured utils / localization / router / theme / open-source licenses packages (+ network, with its GraphQL client when `graphql`, when `foundation.network` is configured) in `<dir>` (default `foundation.dir`, else `foundation`), ignoring `create` |
| `add-vscode-extensions` | `addVscodeExtensions()` | Add recommended extensions to `.vscode/extensions.json` (merges) |
| `add-config` | `addConfig()` | Append the commented `clean-helper:` template to the current pubspec |
| `add-melos-config` | `addMelosConfig()` | melos dev dependency + `melos:` hooks and scripts in the root pubspec |
| `add-agent-context` | `addAgentContext()` | `.agents/` AI context + `AGENTS.md` / `CLAUDE.md` pointers in the current directory |

Global flags, declared on `CleanHelperRunner` and handled in its `runCommand` override:

- `--scope=<app>` — stored in `resolveScope`; narrows monorepo app selection.
- `--version` — calls `printVersion()` and returns before any command runs.


---

## Configuration keys (`clean-helper:` in pubspec.yaml)

| Key | Read by | Stored in |
|---|---|---|
| `version` | `loadPackageConfigs()` (root) and `checkVersionMismatch()` — **after** the monorepo directory change, once `syncAppToolVersion()` has copied the root's value into the app | `rootToolVersionConfig` |
| `mono_repo_apps` | `readMonoRepoApps()` | — |
| `entity_type` | `loadPackageConfigs()` | `entityTypeConfig` (resolved by `resolveEntityType()` → `EntityType.implements` / `mapping` / `domain`; default `implements`, unknown values abort); used by `add-repo` and `add-entity` |
| `default_data_source` | `loadPackageConfigs()` | `defaultDataSourceConfig` (resolved by `resolveDataSource(rest:, gql:)` → `DataSourceType.rest` / `gql`; `--rest` / `--gql` win; default `rest`, unknown values and both flags abort); used by `add-repo` |
| `foundation.dir` | `loadPackageConfigs()` | `packagesDirConfig` (resolved by `resolvePackagesDir()`, default `foundation`) |
| `foundation.<key>.create` (each package) | `loadPackageConfigs()` | `packageCreateConfig` (also in the `PackageConfig` when `name`/`import` is set) |
| `foundation.utils.{name,import,create}` | `loadPackageConfigs()` | `utilsPackageConfig` |
| `foundation.utils.module_name` | `loadPackageConfigs()` | `utilsModuleNameConfig` |
| `foundation.localization.{name,import,create}` | `loadPackageConfigs()` | `localizationPackageConfig` |
| `foundation.localization.<slang key>` | `loadPackageConfigs()` | `slangSettingsConfig` |
| `foundation.overwrite_analysis_options` (or `clean-helper.overwrite_analysis_options`) | `loadPackageConfigs()` | `overwriteAnalysisOptionsConfig` |
| `foundation.use_root_analysis` (or `clean-helper.use_root_analysis`) | `loadPackageConfigs()` | `useRootAnalysisConfig` |
| `foundation.router.{name,import,create}` | `loadPackageConfigs()` | `routerPackageConfig` |
| `foundation.theme.{name,import,create}` | `loadPackageConfigs()` | `themePackageConfig` |
| `foundation.open_source_licenses.{name,import,create}` | `loadPackageConfigs()` | `openSourceLicensesPackageConfig` (resolved by `resolveOpenSourceLicensesPackage()`, default `open_source_licenses`) |
| `foundation.network.{name,import,create}` | `loadPackageConfigs()` | `networkPackageConfig` |
| `foundation.network.module_name` / `.call_adapter_name` / `.auth_interceptor` | `loadPackageConfigs()` | `networkModuleNameConfig` / `callAdapterNameConfig` / `networkAuthInterceptorConfig` |
| `foundation.network.graphql` / `.graphql_call_adapter_name` | `loadPackageConfigs()` | `networkGraphqlConfig` (true only when `true`) / `graphqlCallAdapterNameConfig` (resolved by `resolveGraphqlCallAdapterName()`, default `AppGraphqlCallAdapter`) |

Everything is read from the pubspec in the starting directory — the monorepo root in a monorepo — before `resolveMonoRepoProject()` changes directory. The README's Configuration section documents each key's behaviour for users.

---

## Command lifecycle

```
bin/clean_helper.dart → CleanHelperRunner.run(args)
  runCommand(): --version? → printVersion(), return
                resolveScope = --scope
  <Command>.run() → command function
     ensurePubspec()
       ├─ abort unless ./pubspec.yaml exists
       ├─ loadPackageConfigs()      reads root-pubspec config into globals (first call only)
       ├─ resolveMonoRepoProject()  no lib/? pick an app, chdir into it
       │                            (a lib/ wins: mono_repo_apps and --scope are ignored)
       ├─ requireCleanHelperDependency()  aborts unless clean_helper is a dev dependency
       │                            of the project (and the workspace root); not in init
       └─ checkVersionMismatch()    warns if clean-helper.version ≠ toolVersion
     … generate files (writeFile / overwriteFile) …
     runDartFormat(); runBuildRunner()   (generating commands only)
```

`add-config`, `add-melos-config`, `add-vscode-extensions`, `add-agent-context`, `create-foundation` and `list-mono-repo-apps` skip `ensurePubspec()`: they work on the current directory and never switch into an app.

---

## `init` sequence

1. `ensurePubspec(requireDependency: false)`; `resolveUtilsPackage()`, `resolveLocalizationPackage()`, `resolveRouterPackage()`, `resolveThemePackage()`, `resolveSlangSettings()`
2. `fvmUse()` — skipped in a monorepo app; `addCleanHelperDependency()` — the workspace root and the app
3. `generateAnalysisOptions()`, `runFlutterPubGet()`
4. `createDirectories()` — empty app folders, including the home feature's `data/` and `domain/`; then `removeDefaultWidgetTest()` — deletes `flutter create`'s `test/widget_test.dart` while it still references `MyApp()`
5. `generateFlutterGenFiles()` — `build.yaml`, `assets/colors/colors.xml`
6. `generateCleanRouterPackage()`, `generateThemePackage()`, `generateLocalizationPackage()`, `generateUtilsPackage()`, `generateOpenSourceLicensesPackage()` — each only when its `create` is true
7. `addPackagesWorkspace(created)` — lists the created packages under `workspace:`; adds nothing when none are created
8. `generateCoreFiles()` — main, bootstrap, init service, app, DI (environment-aware, with `@test` modules), router
9. `createFeatureStructure('lib/features/home', 'home', …)`
10. `installDependencies()`, `updateGitignore()`, `addFlutterAssetsToPubSpec()`
11. `addNetworkModule(runBuildRunnerAfter: false)` unless `--skip-network`; `writePackageAnalysisOptions` for every package under `foundation/`; then `generateToolsFiles()` with `--tools` (after the network package, so `tools/bootstrap.dart` includes it)
12. `runSlang(<localization>)` — only if created
13. `runBuildRunner` in `foundation/<utils>` (if created), `foundation/<network>` (unless `--skip-network`) and `foundation/<open_source_licenses>` (if created), then `runBuildRunner()` for the app
14. `runDartFormat()`
15. `sortPubspecDeps()` for the app and the created utils / localization pubspecs
16. `writeToolVersion()`

---

## Versioning

- `toolVersion` (`shared/tool_version.dart`) must match `version:` in `pubspec.yaml`.
- Every release gets a `CHANGELOG.md` section. Released versions aren't amended — later changes go in a new patch version.
- Release with `fvm dart run tool/release.dart` (`--dry-run` first). It checks that you're on `master` with a clean tree and up to date with `origin`, that `toolVersion` matches the pubspec, that the CHANGELOG has the section, and that format and `analyze --fatal-infos` are clean. It then tags `HEAD` with the plain version (`2.0.0`, no `v`), pushes `master` and the tag if `origin` lacks them, and runs `dart pub publish` unless pub.dev already has the version. `--force` skips pub's confirmation.
- Older projects aren't supported: templates only target what the current `init` generates. Breaking changes are called out in the CHANGELOG.
