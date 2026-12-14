/// A workspace package declared under `clean-helper.foundation.<key>` in the
/// pubspec the command was started from.
///
/// [import] is the barrel import URI, e.g. `package:my_utils/my_utils.dart`.
/// [create] is whether `init` generates the package under `packages/<name>`;
/// false means it already exists elsewhere in the workspace.
typedef PackageConfig = ({String name, String import, bool create});

/// Set by [loadPackageConfigs]. [ensurePubspec] loads config only once per
/// process: commands that call other commands (`init` → `add-network-module`)
/// run `ensurePubspec()` again from inside the monorepo app, whose pubspec
/// doesn't hold the root config.
bool packageConfigsLoaded = false;

/// `clean-helper.foundation.<key>.create` for each package key, set by
/// [loadPackageConfigs]. Read on its own so `create: false` also applies to a
/// package that keeps its default name. Missing means true.
Map<String, bool> packageCreateConfig = {};

/// `clean-helper.foundation.dir`, set by [loadPackageConfigs]: the folder,
/// relative to the project, that workspace packages are created in and
/// looked up from. Null means `foundation` (see [resolvePackagesDir]).
String? packagesDirConfig;

/// `clean-helper.foundation.utils`, set by [loadPackageConfigs].
/// Null means the default `<app>_utils` package (see [resolveUtilsPackage]).
PackageConfig? utilsPackageConfig;

/// `clean-helper.foundation.network`, set by [loadPackageConfigs].
/// Null means the default `<app>_network` package (see [resolveNetworkPackage]).
PackageConfig? networkPackageConfig;

/// `clean-helper.foundation.network.module_name`, set by [loadPackageConfigs]:
/// the network package's `@module` class. Null means `<NetworkPascal>Module`.
String? networkModuleNameConfig;

/// `clean-helper.foundation.network.auth_interceptor`, set by
/// [loadPackageConfigs]. True (the default) gives the network package an
/// abstract `AuthInterceptor`, a `noAuthDio` and `NetworkDIKeys`, and the app
/// an `AppAuthInterceptor`.
bool networkAuthInterceptorConfig = true;

/// `clean-helper.foundation.network.graphql`, set by [loadPackageConfigs].
/// True gives the network package a GraphQL Dio (`GraphqlDIKeys`) and the app
/// dio_graphql, its generator and a GraphQL call adapter. Missing means false.
bool networkGraphqlConfig = false;

/// `clean-helper.foundation.network.graphql_call_adapter_name`, set by
/// [loadPackageConfigs]: the dio_graphql call adapter class
/// `add-network-module` generates and `add-repo` uses. Null means
/// `AppGraphqlCallAdapter`.
String? graphqlCallAdapterNameConfig;

/// `clean-helper.default_data_source`, set by [loadPackageConfigs]: the
/// datasource `add-repo` generates without `--rest` / `--gql`. Null means
/// `rest`; see [resolveDataSource].
String? defaultDataSourceConfig;

/// `clean-helper.foundation.localization`, set by [loadPackageConfigs].
/// Null means the default `<app>_localization` package.
PackageConfig? localizationPackageConfig;

/// `clean-helper.foundation.theme`, set by [loadPackageConfigs].
/// Null means the default `<app>_theme` package (see [resolveThemePackage]).
PackageConfig? themePackageConfig;

/// `clean-helper.foundation.open_source_licenses`, set by
/// [loadPackageConfigs]. Null means the default `open_source_licenses`
/// package (see [resolveOpenSourceLicensesPackage]).
PackageConfig? openSourceLicensesPackageConfig;

/// `clean-helper.foundation.router`, set by [loadPackageConfigs].
/// Null means the default `<app>_router` package (see [resolveRouterPackage]).
PackageConfig? routerPackageConfig;

/// `clean-helper.foundation.utils.module_name`, set by [loadPackageConfigs]:
/// the utils package's `@module` class. Null means `<UtilsPascal>Module`.
String? utilsModuleNameConfig;

/// `clean-helper.foundation.network.call_adapter_name`, set by
/// [loadPackageConfigs]: the Retrofit call adapter class `add-network-module`
/// generates in the app and `add-repo` uses. Null means `AppCallAdapter`.
String? callAdapterNameConfig;

/// Slang settings under `clean-helper.foundation.localization` (every scalar
/// key except `name`, `import` and `create`), set by [loadPackageConfigs].
/// Missing keys use the defaults in [resolveSlangSettings].
Map<String, String> slangSettingsConfig = {};

/// `clean-helper.foundation.use_root_analysis` (or `clean-helper.use_root_analysis`),
/// set by [loadPackageConfigs]. True (the default) means monorepo apps and
/// their packages include the workspace root's `analysis_options.yaml`;
/// false, the nearest project's. No effect outside a monorepo app.
bool useRootAnalysisConfig = true;

/// `clean-helper.foundation.overwrite_analysis_options` (or
/// `clean-helper.overwrite_analysis_options`), set by [loadPackageConfigs].
/// True (the default): the `analysis_options.yaml` files clean_helper writes
/// for the app, the workspace root and `create-foundation` replace existing
/// ones. False: existing files are kept.
bool overwriteAnalysisOptionsConfig = true;

/// The monorepo app [resolveMonoRepoProject] switched into, relative to the
/// starting directory (e.g. `apps/shop`). Null when no switch happened.
String? monoRepoAppPath;

/// `clean-helper.version` in the pubspec the command was started from (the
/// workspace root in a monorepo), set by [loadPackageConfigs]. In a
/// monorepo app, [syncAppToolVersion] copies it into the app's pubspec.
String? rootToolVersionConfig;

/// `clean-helper.entity_type`, set by [loadPackageConfigs]. Null means
/// `implements`; see [resolveEntityType].
String? entityTypeConfig;
