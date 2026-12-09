# Command: add-network-module

**Entry point:** `lib/src/commands/add_network_module.dart` → `addNetworkModule({runBuildRunnerAfter})`
**Runner:** `AddNetworkModuleCommand`. Also called by `init` unless `--skip-network` (with `runBuildRunnerAfter: false`; `init` runs build_runner itself).

## Usage

```bash
clean-helper add-network-module
```

It's idempotent: package files are only written when the package is created, app files go through `writeFile`, and the patches skip when their marker is present.

## Flow

1. `ensurePubspec()`
2. `network = resolveNetworkPackage()` (default `<app>_network`), `auth = networkAuthInterceptorConfig` (default `true`), `graphql = networkGraphqlConfig` (default `false`)
3. If `network.create` and `foundation/<network>/pubspec.yaml` doesn't exist: `generateNetworkPackage(network, moduleName: resolveNetworkModuleName(network), auth:, graphql:)`, then `addPackagesWorkspace(['foundation/<network>'])`. Otherwise, with `graphql`, a created package without `lib/src/graphql/graphql_di_keys.dart` gets `addGraphqlToNetworkPackage()`: the GraphQL files, the barrel rewritten with their exports, and `flutter pub add dio_graphql` in the package
4. `writePackageAnalysisOptions(['foundation/<network>'])` — the existing package follows `use_root_analysis` / `overwrite_analysis_options` too
5. `generateNetworkAppFiles(network.import, utils.import, callAdapterName: resolveCallAdapterName(), auth:)` — app side, see below; with `graphql` also `generateGraphqlAppFiles(…, callAdapterName: resolveGraphqlCallAdapterName(), auth:)`
6. `installNetworkDependencies(network.name, graphql:)` — `flutter pub add <network> dio dio_lens retrofit json_annotation [dio_graphql]` and `--dev retrofit_generator json_serializable [dio_graphql_generator]`
7. `patchDiInitializer(network.import, '<NetworkPascal>PackageModule')` — rewrites `externalPackageModulesAfter: [...]` in `lib/app/di/di_initializer.dart` with the module appended (one entry per line) and adds the import via `insertSortedImport`
8. `patchDioLensInit()` — inserts `DioLens.init(...)` (`dio_lens_init` template) after `Bloc.observer = diContainer();` in `lib/app/init_service.dart` and adds the `dio_lens` import
9. `sortPubspecDeps` for a created package, `runDartFormat()`, then (unless `runBuildRunnerAfter: false`) build_runner in `foundation/<network>` if it exists, then in the app

## Network package (`generateNetworkPackage`)

`scaffoldPackage` + `patchPackagePubspec` (`network_pubspec_tail`: dio, dio_lens, freezed_annotation, injectable, retrofit; dev build_runner, freezed, injectable_generator — no workspace packages), then:

| File | Template | Notes |
|---|---|---|
| barrel (from `import`) | `network_lib_export(prefix, auth:)` | exports the micro-package module, `NetworkConfig` and `NetworkDIKeys`; with auth also `AuthInterceptor` |
| `lib/src/di/di_initializer.dart` | `micro_package_di_initializer` | → `<NetworkPascal>PackageModule` |
| `lib/src/di/<network>_module.dart` | `network_package_module(moduleName, auth:)` | `@Named(NetworkDIKeys.baseOptions)` `BaseOptions` from `NetworkConfig`, injected by name into the Dios; `RetrofitLogger` as `ParseErrorLogger`; `Dio` (auth, Dio Lens `'api'`); with auth a `@Named(NetworkDIKeys.noAuthDio)` Dio (Dio Lens `NetworkDIKeys.noAuthDio`); always a `@Named(NetworkDIKeys.noBaseOptionsDio)` `Dio()` without `BaseOptions` |
| `lib/src/models/network_config.dart` | `network_config` | `@freezed`; the app registers one |
| `lib/src/utils/retrofit_logger.dart` | `retrofit_logger(packageName)` | logs via `dart:developer` |
| `lib/src/interceptors/auth_interceptor.dart` | `auth_interceptor` | auth only — abstract; `getAccessToken`, `refreshAccessToken`, `onRefreshFailed`, `shouldRefresh`, header hooks; one shared refresh, one retry via `noAuthDio` |
| `lib/src/network_di_keys.dart` | `network_di_keys(packageName, auth:)` | always: `baseOptions` = `'<networkCamel>BaseOptions'`, `noBaseOptionsDio`; with auth `noAuthDio` |

## App side (`generateNetworkAppFiles`)

| File | Template |
|---|---|
| `lib/core/network/constants/api_paths.dart` | `core_api_paths` |
| `lib/core/data/models/error_model.dart` | `error_model` — `@freezed`, `static ErrorModel? tryParse(Object? data)` |
| `lib/core/network/failures/api_failure.dart` | `api_failure(utilsImport)` — `ApiFailure extends Failure` (`statusCode`, `error`) |
| `lib/core/network/adapters/app_call_adapter.dart` | `app_call_adapter(callAdapterName, utilsImport)` — `TaskEither.tryCatch`; `DioException` → `ApiFailure` |
| `lib/core/network/di/network_config_module.dart` | `network_config_module(networkImport, auth:)` — `@dev @prod` `NetworkConfig` (base URL, `User-Agent` from `PackageInfo`); with auth `AppAuthInterceptor` as `AuthInterceptor` |
| `lib/core/network/interceptors/app_auth_interceptor.dart` | `app_auth_interceptor(networkImport)` — auth only |
| `lib/core/network/di/test_environment_network_config_module.dart` | `test_environment_network_config_module(networkImport)` — `@test` `NetworkConfig` |

`add-repo` treats `network_config_module.dart` as the sign that the app is wired, and only then generates REST datasources.

## GraphQL (`foundation.network.graphql: true`)

A second client, kept apart from REST so REST interceptors never see GraphQL operations, in separate files so it can be added to an existing package.

Package (`generateNetworkGraphqlFiles`, `overwriteFile`; the pubspec tail adds `dio_graphql`):

| File | Template | Notes |
|---|---|---|
| `lib/src/graphql/graphql_di_keys.dart` | `graphql_di_keys(packageName, auth:)` | `GraphqlDIKeys`: `config` / `baseOptions` (`<networkCamel>GraphqlConfig` / `…GraphqlBaseOptions`), `dio` (`graphqlDio`); with auth `noAuthDio` (`noAuthGraphqlDio`) |
| `lib/src/graphql/graphql_logger.dart` | `graphql_logger(packageName)` | dio_graphql `ParseErrorLogger` via `dart:developer` |
| `lib/src/graphql/graphql_auth_interceptor.dart` | `graphql_auth_interceptor` | auth only — abstract, `extends GqlInterceptor`; token in `onOperation`; `onResult` refreshes once (shared) on `shouldRefresh` (401 or `UNAUTHENTICATED`) and `retry`s once via `noAuthDio` |
| `lib/src/di/<network>_graphql_module.dart` | `network_graphql_module(moduleName, auth:)` | `<moduleName minus Module>GraphqlModule`: named `BaseOptions` from the `@Named(GraphqlDIKeys.config)` `NetworkConfig`, `GraphqlLogger` as `ParseErrorLogger`, `@Named(GraphqlDIKeys.dio)` Dio (auth, Dio Lens `graphqlDio`), with auth the `noAuthDio` |

The barrel also exports `GraphqlDIKeys` and, with auth, `GraphqlAuthInterceptor`.

App (`generateGraphqlAppFiles`, `writeFile`):

| File | Template |
|---|---|
| `lib/core/network/constants/api_paths.dart` | `core_api_paths(graphql: true)`; an existing file gets `graphqlUrlConstant` before its last `}` unless it mentions `graphqlUrl` |
| `lib/core/network/failures/graphql_failure.dart` | `graphql_failure(utilsImport)` — `GraphqlFailure` (`statusCode`, `errors`, `code`) |
| `lib/core/network/adapters/app_graphql_call_adapter.dart` | `app_graphql_call_adapter(className, utilsImport)` — `GraphQLException` → `GraphqlFailure`, `DioException` → `ApiFailure` |
| `lib/core/network/interceptors/app_graphql_auth_interceptor.dart` | `app_graphql_auth_interceptor(networkImport)` — auth only |
| `lib/core/network/di/graphql_config_module.dart` | `graphql_config_module(networkImport, auth:)` — `@dev @prod @Named(GraphqlDIKeys.config)` `NetworkConfig(ApiPaths.graphqlUrl)`; with auth `AppGraphqlAuthInterceptor` as `GraphqlAuthInterceptor` |
| `lib/core/network/di/test_environment_graphql_config_module.dart` | `test_environment_graphql_config_module(networkImport)` |

`add-repo --gql` (or `default_data_source: gql`) needs `graphql_config_module.dart`.

Errors aren't handled by an interceptor: the app's call adapter turns a failed call into `ApiFailure`, using `ErrorModel.tryParse` on the response body. `add-repo`'s REST datasources use it via `@RestApi(callAdapter: <callAdapterName>)`.
