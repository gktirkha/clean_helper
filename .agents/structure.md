# Repository Structure

Each file under `lib/src/` holds one public symbol, named after the file (exceptions in `agent_rules.md`). Update this list whenever you add, rename or remove a file.

```
clean_helper/
├── bin/
│   └── clean_helper.dart              the only entry point: CleanHelperRunner().run(args)
├── lib/
│   ├── clean_helper.dart              exports lib/src/commands/*.dart only
│   └── src/
│       ├── runner/
│       │   ├── clean_helper_runner.dart          CleanHelperRunner — --scope, --version, registers every command
│       │   └── commands/<command>_command.dart   one args Command class per CLI command
│       ├── commands/                  one entry-point function per command
│       ├── functions/                 helpers, grouped by command
│       └── templates/                 generated file contents
├── tool/release.dart                  maintainer release script (tag, push, publish); excluded by .pubignore
├── .agents/                           these docs
├── CHANGELOG.md
├── README.md                          user-facing docs
└── pubspec.yaml                       version must equal toolVersion
```

---

## `lib/src/commands/`

| File | Function | Command |
|---|---|---|
| `add_entity.dart` | `addEntity(args, {runBuildRunnerAfter})` | `add-entity` |
| `add_feature.dart` | `addFeature(args, {withDi, runBuildRunnerAfter})` | `add-feature` |
| `create_foundation.dart` | `createFoundation({dir})` — skips `ensurePubspec()` | `create-foundation` |
| `add_config.dart` | `addConfig()` — skips `ensurePubspec()` | `add-config` |
| `add_vscode_extensions.dart` | `addVscodeExtensions()` — skips `ensurePubspec()` | `add-vscode-extensions` |
| `add_melos_config.dart` | `addMelosConfig()` — skips `ensurePubspec()` | `add-melos-config` |
| `add_agent_context.dart` | `addAgentContext()` — skips `ensurePubspec()` | `add-agent-context` |
| `add_network_module.dart` | `addNetworkModule({runBuildRunnerAfter})` | `add-network-module` |
| `add_repo.dart` | `addRepo(args, {runBuildRunnerAfter, noDataSource, rest, gql, addSample})` | `add-repo` |
| `bootstrap.dart` | `runBootstrapCommand()` (async) | `bootstrap` |
| `build_runner.dart` | `runBuildRunnerCommand(args)` | `build-runner` |
| `generate_localizations.dart` | `runGenerateLocalizationsCommand()` | `generate-localizations` |
| `generate_tools.dart` | `generateTools({overwrite})` | `generate-tools` |
| `init.dart` | `runInit({withNetwork, withDi, withTools, withAgentContext})` (async; `withNetwork` / `withDi` default `true`, turned off by `--skip-network` / `--skip-di`; `withTools` / `withAgentContext` default `false`, on with `--tools` / `--agent-context`) | `init` |
| `list_mono_repo_apps.dart` | `listMonoRepoApps()` — skips `ensurePubspec()` | `list-mono-repo-apps` |
| `print_version.dart` | `printVersion()` | global `--version` |
| `regenerate_router.dart` | `regenerateRouter()` | `regenerate-router` |
| `remove_feature.dart` | `removeFeature(args, {runBuildRunnerAfter})` | `remove-feature` |

---

## `lib/src/functions/`

### `shared/` — used by every command

| File | Symbol | Purpose |
|---|---|---|
| `abort.dart` | `abort(message)` → `Never` | Print `❌` and exit 1 |
| `camel_case.dart` | `camelCase` | `user_profile` → `userProfile` |
| `pascal_case.dart` | `pascalCase` | → `UserProfile` |
| `kebab_case.dart` | `kebabCase` | → `user-profile` |
| `sort_imports.dart` | `sortImports(imports)` | Join import directives alphabetically |
| `ensure_pubspec.dart` | `ensurePubspec({requireDependency})` | First call of every command: config → monorepo → dev dependency → version check |
| `has_dev_dependency.dart` | `hasDevDependency(package, {dir})` | Whether a pubspec lists a package under `dev_dependencies` |
| `missing_clean_helper_dirs.dart` | `missingCleanHelperDirs()` | The workspace root (in a monorepo app) and the project, where clean_helper isn't a dev dependency |
| `require_clean_helper_dependency.dart` | `requireCleanHelperDependency()` | Abort with the `pub add` commands when it's missing |
| `add_clean_helper_dependency.dart` | `addCleanHelperDependency()` | Setup commands: add `dev:clean_helper:^<toolVersion>` where it's missing |
| `load_package_configs.dart` | `loadPackageConfigs()` | Fill the config globals from the starting-directory pubspec |
| `package_configs.dart` | `PackageConfig` typedef `(name, import, create)`; `packageConfigsLoaded`, `packagesDirConfig`, `packageCreateConfig`, `overwriteAnalysisOptionsConfig`, `networkModuleNameConfig`, `networkAuthInterceptorConfig`, `networkGraphqlConfig`, `graphqlCallAdapterNameConfig`, `defaultDataSourceConfig`, `useRootAnalysisConfig`, `monoRepoAppPath`, `utilsPackageConfig`, `networkPackageConfig`, `localizationPackageConfig`, `routerPackageConfig`, `utilsModuleNameConfig`, `callAdapterNameConfig`, `themePackageConfig`, `openSourceLicensesPackageConfig`, `slangSettingsConfig` | Config globals |
| `read_clean_helper_fields.dart` | `readCleanHelperFields(path)` | Scalar children of `clean-helper.<path…>` |
| `read_package_config.dart` | `readPackageConfig(key)` | `foundation.<key>` → `PackageConfig?` |
| `resolve_utils_package.dart` | `resolveUtilsPackage()` | Configured utils package or `<app>_utils` |
| `entity_type.dart` | `EntityType` enum, `resolveEntityType()` | `clean-helper.entity_type` → `implements` (default) / `mapping` / `domain` |
| `data_source_type.dart` | `DataSourceType` enum, `resolveDataSource({rest, gql})` | `--rest` / `--gql`, else `clean-helper.default_data_source` → `rest` (default) / `gql` |
| `resolve_localization_package.dart` | `resolveLocalizationPackage()` | Configured localization package or `<app>_localization` |
| `resolve_router_package.dart` | `resolveRouterPackage()` | Configured router package or `<app>_router` |
| `resolve_slang_settings.dart` | `resolveSlangSettings()` | slang defaults + `slangSettingsConfig` |
| `resolve_theme_package.dart` | `resolveThemePackage()` | Configured theme package or `<app>_theme` |
| `theme_base.dart` | `themeBase(theme)` | Theme package name without `_theme` — the `<Base>` of its classes and files |
| `resolve_network_package.dart` | `resolveNetworkPackage()` | Configured network package or `<app>_network` |
| `resolve_open_source_licenses_package.dart` | `resolveOpenSourceLicensesPackage()` | Configured open-source licenses package or `open_source_licenses` (not app-prefixed) |
| `resolve_network_module_name.dart` | `resolveNetworkModuleName(network)` | `module_name` ?? `<NetworkPascal>Module` |
| `resolve_utils_module_name.dart` | `resolveUtilsModuleName(utils)` | `module_name` ?? `<UtilsPascal>Module` |
| `resolve_call_adapter_name.dart` | `resolveCallAdapterName()` | `foundation.network.call_adapter_name` ?? `AppCallAdapter` |
| `resolve_graphql_call_adapter_name.dart` | `resolveGraphqlCallAdapterName()` | `foundation.network.graphql_call_adapter_name` ?? `AppGraphqlCallAdapter` |
| `write_package_analysis_options.dart` | `writePackageAnalysisOptions(packageDirs)` | Each existing package's `include:` file (current project's or root's rules), via `writeAnalysisOptions` |
| `write_analysis_options.dart` | `writeAnalysisOptions(path, content)` | `overwriteFile` or, with `overwrite_analysis_options: false`, `writeFile` |
| `app_router_module_path.dart` | `appRouterModulePath()` | `lib/app/router/<app>_router_module.dart` for the current app |
| `analysis_options_include.dart` | `analysisOptionsInclude(dir)` | `include:` path for a project's `analysis_options.yaml`, or null for full rules |
| `package_barrel_path.dart` | `packageBarrelPath(package, parentDir)` | `<parentDir>/<name>/lib/<file from import>` |
| `resolve_packages_dir.dart` | `resolvePackagesDir()` | `foundation.dir`, else `foundation` — the folder every command creates and finds workspace packages in |
| `package_barrel_prefix.dart` | `packageBarrelPrefix(package)` | `../` prefix from a nested barrel back to `lib/` |
| `read_mono_repo_apps.dart` | `readMonoRepoApps()` | `mono_repo_apps` list |
| `read_package_name.dart` | `readPackageName()` | `name:` from the current pubspec |
| `resolve_mono_repo_project.dart` | `resolveMonoRepoProject()` | No `lib/`? Select an app and `chdir` into it. A `lib/` means a single app, even if `mono_repo_apps` is declared — so a monorepo root must not have one |
| `prompt_project_selection.dart` | `promptProjectSelection(apps, {title})` | Numbered stdin prompt |
| `scope_option.dart` | `resolveScope` | `--scope` value |
| `check_version_mismatch.dart` | `checkVersionMismatch()` | Warn if `clean-helper.version` ≠ `toolVersion` |
| `sync_app_tool_version.dart` | `syncAppToolVersion()` | In a monorepo app, copy the root's `clean-helper.version` into the app's pubspec |
| `tool_version.dart` | `toolVersion` | Must equal pubspec `version:` |
| `write_file.dart` | `writeFile`, `overwriteFile` | The only way to write target files |
| `insert_sorted_import.dart` | `insertSortedImport(content, line)` | Patch helper — adds an import at its sorted place within its `dart:` / `package:` / relative section |
| `run_command.dart` | `runCommand(cmd, {workingDirectory})` | Run a process; on failure print its output and abort |
| `run_command_streamed.dart` | `runCommandStreamed(cmd)` | Same, printing the output as-is; aborts on failure |
| `fvm_exec.dart` | `fvmExec(exe)` | `['fvm', exe]` or `[exe]` |
| `fvm_use.dart` | `fvmUse()` (async) | Interactive `fvm use`; skipped when `monoRepoAppPath` is set |

### `init/` — `runInit()` and helpers reused by other commands

| File | Function |
|---|---|
| `generate_analysis_options.dart` | `generateAnalysisOptions()` — full rules, or an include of the root's with `use_root_analysis` in a monorepo app; via `writeAnalysisOptions` |
| `run_flutter_pub_get.dart` | `runFlutterPubGet()` |
| `remove_default_widget_test.dart` | `removeDefaultWidgetTest()` — deletes `test/widget_test.dart` while it still references `MyApp()` |
| `create_directories.dart` | `createDirectories()` — empty app folders; with `scaffold_package.dart`, the only places allowed to call `Directory.createSync` |
| `generate_flutter_gen_files.dart` | `generateFlutterGenFiles()` |
| `scaffold_package.dart` | `scaffoldPackage(package, {required parentDir})` — creates `parentDir`, `flutter create --template package --no-pub`, delete unused scaffold files, write an including `analysis_options.yaml` |
| `generate_clean_router_package.dart` | `generateCleanRouterPackage(router, {required parentDir})` — `lib/src/<name>_base.dart`, `<name>_refresh.dart` |
| `generate_localization_package.dart` | `generateLocalizationPackage(localization, slangSettings, {required parentDir})` |
| `generate_utils_package.dart` | `generateUtilsPackage(utils, {moduleName, required parentDir})` |
| `generate_theme_package.dart` | `generateThemePackage(theme, {required parentDir})` |
| `generate_open_source_licenses_package.dart` | `generateOpenSourceLicensesPackage(package, {required parentDir})` — models, strings, `OssLicensesPage`, tests, README |
| `generate_network_package.dart` | `generateNetworkPackage(network, {moduleName, auth, parentDir, graphql})` |
| `generate_network_graphql_files.dart` | `generateNetworkGraphqlFiles(network, {moduleName, auth, parentDir})` — the package's GraphQL Dio module, `GraphqlDIKeys`, `GraphqlLogger`, `GraphqlAuthInterceptor` |
| `patch_package_pubspec.dart` | `patchPackagePubspec(packagePath, pubspecTail)` |
| `add_packages_workspace.dart` | `addPackagesWorkspace(packagePaths)` — no-op for an empty list; then `warnStaleWorkspaceEntries` |
| `warn_stale_workspace_entries.dart` | `warnStaleWorkspaceEntries(pubspec)` — warns about `workspace:` paths without a `pubspec.yaml` |
| `generate_core_files.dart` | `generateCoreFiles({utils, localization, router, theme})` — app skeleton, `<app>_router*.dart`, `test/architecture_test.dart`, `test/helpers/test_di.dart` |
| `generate_tools_files.dart` | `generateToolsFiles({overwrite})` — no-op in a monorepo app |
| `install_dependencies.dart` | `installDependencies(workspacePackages)` |
| `update_gitignore.dart` | `updateGitignore()` |
| `add_flutter_assets_to_pubspec.dart` | `addFlutterAssetsToPubSpec()` |
| `run_slang.dart` | `runSlang(localizationPackageName, {required parentDir})` |
| `run_build_runner.dart` | `runBuildRunner({workingDirectory})` |
| `run_dart_format.dart` | `runDartFormat()` |
| `sort_pubspec_deps.dart` | `sortPubspecDeps([path])` |
| `write_tool_version.dart` | `writeToolVersion([version = toolVersion])` |

### `feature/` — `add-feature`

`create_feature_structure.dart` → `createFeatureStructure(basePath, feature, utilsImport, router, {withDi})` (also used by `init` for the home feature); aborts when the feature is named after the app, since both would generate `<AppPascal>Router`. It calls the `generateFeature*` helpers: `routes`, `navigation`, `navigation_impl`, `page`, `page_provider`, `router`, `bloc`, `module`. `patch_router_module.dart` → `patchRouterModule(feature)`. `build_router_module.dart` → `buildRouterModule(features)`, which sorts features and is the single source of `<app>_router_module.dart` content.

### `repo/` — `add-repo`

| File | Function |
|---|---|
| `generate_domain_repo.dart` | `generateDomainRepo(dir, name, utilsImport, {addSample})` |
| `generate_data_source_base.dart` | `generateDataSourceBase(dataDir, name, utilsImport, {addSample})` |
| `generate_data_repo.dart` | `generateDataRepo(dataDir, name, utilsImport, {addSample})` |
| `generate_rest_data_source.dart` | `generateRestDataSource(dataDir, feature, name, utilsImport, {callAdapter, addSample})` |
| `generate_gql_data_source.dart` | `generateGqlDataSource(dataDir, name, utilsImport, networkImport, type, {callAdapter, addSample})` |
| `generate_use_cases.dart` | `generateUseCases(feature, name, utilsImport)` |
| `generate_api_paths.dart` | `generateApiPaths(dataDir, feature, name)` |
| `generate_request_model.dart` / `generate_response_model.dart` | request/response models |

### Other groups

| Folder | Files → functions |
|---|---|
| `entity/` | `generateEntityFile(dir, name)`, `generateModelFile(dir, name, entityImport)` |
| `add_network_module/` | `generateNetworkAppFiles(networkImport, utilsImport, {callAdapterName, auth})`, `generateGraphqlAppFiles(networkImport, utilsImport, {callAdapterName, auth})`, `addGraphqlToNetworkPackage(network, {moduleName, auth, parentDir})`, `installNetworkDependencies(networkName, {graphql})`, `patchDiInitializer(packageImport, packageModule)`, `patchDioLensInit()` |
| `remove_feature/` | `deleteFeatureFiles(feature)`, `unpatchRouterModule(feature)` |
| `build_runner/` | `runBuildRunnerBuild()`, `runBuildRunnerClean()` |
| `config/` | `addConfigToPubspec()`, `findMonoRepoApps()` |
| `vscode/` | `writeVscodeExtensions()` |
| `melos/` | `installMelos()`, `addMelosToPubspec()` |
| `agent_context/` | `generateAgentContext()`, `resolveAgentContextInfo()` → `AgentContextInfo`, `writeAgentPointer(path)`, `agentCommandDocs` (`AgentCommandDoc` records) |

---

## `lib/src/templates/`

Each file is `<name>_template.dart` → `<name>Template(...)`.

| Area | Templates |
|---|---|
| App skeleton | `main_dart`, `main_app_dart`, `bootstrap_dart`, `init_service`, `di_container`, `di_initializer`, `app_module`, `core_module`, `test_environment_core_module`, `app_theme`, `app_go_router`, `app_go_router_redirect`, `app_router_module_build` (via `buildRouterModule`), `architecture_test`, `test_di` |
| Feature | `feature_routes`, `feature_navigation`, `feature_navigation_impl`, `feature_router`, `feature_page`, `feature_page_provider`, `feature_bloc`, `feature_event`, `feature_state`, `feature_module` |
| Repo | `domain_repo`, `data_source_base`, `data_repo`, `rest_data_source`, `gql_data_source`, `feature_api_paths`, `request_model`, `response_model`, `get_use_case`, `post_use_case`, `get_use_case_params`, `post_use_case_params` |
| Entity | `entity`, `model` |
| Network package | `network_lib_export`, `network_pubspec_tail`, `network_package_module`, `network_config`, `network_di_keys`, `retrofit_logger`, `auth_interceptor`; GraphQL: `network_graphql_module`, `graphql_di_keys`, `graphql_logger`, `graphql_auth_interceptor` |
| App network files | `core_api_paths` (+ `graphqlUrlConstant`), `error_model`, `api_failure`, `app_call_adapter`, `network_config_module`, `test_environment_network_config_module`, `app_auth_interceptor`, `dio_lens_init`; GraphQL: `graphql_config_module`, `test_environment_graphql_config_module`, `app_graphql_call_adapter`, `graphql_failure`, `app_graphql_auth_interceptor` |
| Utils package | `utils_lib_export`, `utils_pubspec_tail`, `context_utils`, `di_container` (shared with the app), `utils_module`, `micro_package_di_initializer` (shared with the network package), `app_logger`, `app_bloc_observer`, `debounce`, `failure`, `type_definitions`, `get_current_function_name`, `list_to_model_list`, `safe_cast`, `safe_execute`, `safe_execute_task`, `use_case_base` |
| Localization package | `localization_lib_export`, `localization_pubspec_tail`, `localization_slang_yaml`, `string_extension`, `en_locale` |
| Theme package | `theme_lib_export`, `theme_pubspec_tail`, `theme_adaptive_color`, `theme_resolver`, `theme_data`, `theme_scope`, `theme_widget`, `theme_material_theme` |
| Open-source licenses package | `oss_lib_export` (`prefix`), `oss_pubspec_tail`, `oss_package`, `oss_license_catalog`, `oss_licenses_strings`, `oss_licenses_page`, `oss_package_details`, `oss_widgets`, `oss_test` (`import`), `oss_readme` (`name`, `import`) — sources copied verbatim as raw strings |
| clean_router package | `clean_router_base`, `clean_router_refresh`, `clean_router_lib_export`, `clean_router_pubspec_tail` |
| Project config | `analysis_options`, `analysis_options_include`, `build_yaml`, `colors_xml`, `gitignore` |
| Tools | `tools_command_runner`, `tools_clean`, `tools_bootstrap`, `tools_write_key_properties`, `tools_build_android`, `tools_build_config` |
| Melos | `melos_config` (`version`, `licensesPackage`) |
| Config | `clean_helper_config` (`version`, `apps`) |
| AI context | `agent_context_readme` (`info`, `version`), `agent_context_rules`, `agent_context_architecture`, `agent_context_command` (`AgentCommandDoc`), `agent_context_native_changes` (+ `nativeChangesFileName`), `agent_context_native_skill` (+ `nativeSkillName`, `nativeSkillDescription`), `claude_native_skill_pointer`, `agents_md` (+ `agentsMdPointerLine`) |
| VS Code | `vscode_extensions` (`recommendations`) + the `vscodeRecommendedExtensions` list |

Templates that take configurable input:

| Template | Parameters beyond names |
|---|---|
| `domain_repo`, `data_source_base`, `data_repo` | `utilsImport`, `addSample` |
| `rest_data_source` | `utilsImport`, `callAdapter`, `addSample` (imports the app's `adapters/app_call_adapter.dart`) |
| `gql_data_source` | `utilsImport`, `networkImport` (`GraphqlDIKeys`), `callAdapter`, `addSample` (imports `adapters/app_graphql_call_adapter.dart`) |
| `network_graphql_module` | `moduleName`, `auth` |
| `graphql_di_keys` | `packageName`, `auth` |
| `graphql_logger` | `packageName` |
| `graphql_config_module` | `networkImport`, `auth` |
| `app_graphql_call_adapter` | `className`, `utilsImport` |
| `graphql_failure` | `utilsImport` |
| `core_api_paths` | `graphql` |
| `network_pubspec_tail` | `graphql` |
| `get_use_case`, `post_use_case` | `utilsImport` |
| `dio_lens_init` | `indent` |
| `app_call_adapter` | `className`, `utilsImport` |
| `api_failure` | `utilsImport` |
| `retrofit_logger` | `packageName` (the `dart:developer` log name) |
| `network_package_module` | `moduleName`, `auth` |
| `network_di_keys` | `packageName` (→ `<networkCamel>BaseOptions`), `auth` |
| `network_lib_export` | barrel `prefix`, `auth`, `graphql` |
| `network_config_module` | `networkImport`, `auth` |
| `app_auth_interceptor` | `networkImport` |
| `di_initializer` | `utilsImport`, `utilsPackageModule` |
| `init_service` | `utilsImport`, `localizationImport` (`init({environment})`) |
| `test_environment_core_module` | `appName` |
| `architecture_test` | `appName`, `foundationDir`, `themePackage` |
| `test_di` | `appName` |
| `test_environment_network_config_module` | `networkImport` |
| `app_go_router` | `appName`, `routerImport`, `routerPrefix` (`<RouterPascal>`) |
| `feature_router` | `routerImport`, `routerPrefix` |
| `app_go_router_redirect` | `appName`, `routerPrefix` |
| `app_router_module_build` | `appName`, `features` |
| `main_app_dart` | `appName`, `localizationImport`, `themeImport`, `themeBase` |
| `app_theme` | `themeImport`, `base` |
| `theme_lib_export` | `base`, barrel `prefix` |
| `theme_data`, `theme_scope`, `theme_widget`, `theme_material_theme` | `base` (theme package name without `_theme`) |
| `clean_router_base`, `clean_router_refresh` | class `prefix` (`<RouterPascal>`) |
| `utils_lib_export` | barrel `prefix` |
| `clean_router_lib_export` | package `name` (file names), barrel `prefix` |
| `localization_lib_export` | `generatedFile`, barrel `prefix` |
| `localization_slang_yaml` | slang settings map |
| `string_extension` | `generatedFile`, `translateVar` |
| `utils_module` | full `moduleName` |
| `feature_navigation_impl` | `utilsImport` |
| `tools_bootstrap` | `localizationDir`, `buildDirs` (only packages under `foundation/`) |
