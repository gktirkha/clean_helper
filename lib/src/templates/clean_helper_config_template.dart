/// The `clean-helper:` block `add-config` appends to `pubspec.yaml`: every
/// key with a `##` comment above it; commented-out options use a single `#`. Active values are the defaults, so adding the
/// block changes nothing; app-dependent keys are commented out. [apps] fills
/// `mono_repo_apps` (commented out when empty).
String cleanHelperConfigTemplate({
  required String version,
  List<String> apps = const [],
}) {
  final monoRepoApps = apps.isEmpty
      ? '''
  # mono_repo_apps:
  #   - apps/consumer
  #   - apps/organizer'''
      : '  mono_repo_apps:\n${apps.map((a) => '    - $a').join('\n')}';

  return '''

clean-helper:
  ## Stamped by `init`; every command warns when it differs from the running tool.
  version: $version

  ## Monorepo only: app folders, relative to this pubspec. Commands run from
  ## here switch into one of them (pick with --scope=<folder name>).
$monoRepoApps

  ## How domain entities relate to data models (add-repo, add-entity).
  ## implements: abstract entity; the freezed model implements it.
  ## mapping: freezed entity; the freezed JSON model maps to it with toEntity().
  ## domain: freezed entity with fromJson; no model, Retrofit parses the entity.
  ## Default: implements.
  entity_type: implements

  ## The datasource add-repo generates; --rest / --gql override it.
  ## rest: Retrofit on the default Dio.
  ## gql: dio_graphql on the GraphQL Dio (needs foundation.network.graphql).
  ## Default: rest.
  default_data_source: rest

  ## Workspace packages and the folder they live in.
  foundation:
    ## Folder the packages are created in and looked up from, relative to the
    ## project (create-foundation: the current directory). Default: foundation.
    dir: foundation

    ## Shared code: Failure, UseCaseBase, safeExecuteTask, AppLogger, …
    utils:
      ## Package name. Default: <app>_utils.
      # name: my_app_utils
      ## Barrel import; the barrel is written at this path.
      ## Default: package:<name>/<name>.dart.
      # import: package:my_app_utils/my_app_utils.dart
      ## false: init doesn't generate it; it already exists in the workspace.
      ## create-foundation ignores this. Default: true.
      create: true
      ## The @module class that registers BlocObserver. Default: <UtilsPascal>Module.
      # module_name: MyAppUtilsModule

    ## slang translations, used by MainApp and InitService.
    localization:
      ## Package name. Default: <app>_localization.
      # name: my_app_localization
      ## Barrel import. Default: package:<name>/<name>.dart.
      # import: package:my_app_localization/my_app_localization.dart
      ## Same as utils.create.
      create: true
      ## Every key below is written to the package's slang.yaml.
      ## Default locale; the first locale file is <base_locale><input_file_pattern>.
      base_locale: en
      fallback_strategy: base_locale
      ## Where the locale files live, inside the package.
      input_directory: assets/locales
      input_file_pattern: .locale.json
      ## Generated code; must be inside lib/. The barrel exports it.
      output_directory: lib/src/generated
      output_file_name: locales.g.dart
      ## Variable used for translations (locales.general.…), in String.tr.
      translate_var: locales

    ## <RouterPascal>Base / <RouterPascal>Refresh (<App>RouterBase by default),
    ## used by <AppPascal>Router and feature routers.
    router:
      ## Package name. Default: <app>_router.
      # name: my_app_router
      ## Barrel import. Default: package:<name>/<name>.dart.
      # import: package:my_app_router/my_app_router.dart
      ## Same as utils.create.
      create: true

    ## Adaptive light/dark design tokens (<Base>ThemeData, AdaptiveColor) and
    ## <Base>Theme above MaterialApp; <Base> is the name without `_theme`.
    theme:
      ## Package name. Default: <app>_theme.
      # name: my_app_theme
      ## Barrel import. Default: package:<name>/<name>.dart.
      # import: package:my_app_theme/my_app_theme.dart
      ## Same as utils.create.
      create: true

    ## License screen (OssLicensesPage, OssLicenseCatalog) for the data
    ## melos generate_license writes with dart_pubspec_licenses. Not added to
    ## the app's dependencies.
    open_source_licenses:
      ## Package name; the same in every app. Default: open_source_licenses.
      # name: open_source_licenses
      ## Barrel import. Default: package:<name>/<name>.dart.
      # import: package:open_source_licenses/open_source_licenses.dart
      ## Same as utils.create.
      create: true

    ## Dio, NetworkConfig and the auth interceptor, created by
    ## add-network-module and init.
    network:
      ## Package name. Default: <app>_network.
      # name: my_app_network
      ## Barrel import. Default: package:<name>/<name>.dart.
      # import: package:my_app_network/my_app_network.dart
      ## Same as utils.create.
      create: true
      ## The package's @module class. Default: <NetworkPascal>Module.
      # module_name: MyAppNetworkModule
      ## The app's Retrofit call adapter (lib/core/network/adapters/), which
      ## turns errors into ApiFailure; used by add-repo in
      ## @RestApi(callAdapter: …). Default: AppCallAdapter.
      # call_adapter_name: AppCallAdapter
      ## Token handling: abstract AuthInterceptor + noAuthDio in the package,
      ## AppAuthInterceptor in the app. Default: true.
      auth_interceptor: true
      ## GraphQL client: a GraphQL Dio (GraphqlDIKeys) in the package,
      ## dio_graphql + dio_graphql_generator, GraphqlConfigModule and a
      ## GraphQL call adapter in the app. Default: false.
      graphql: false
      ## The app's dio_graphql call adapter (lib/core/network/adapters/), which
      ## turns GraphQL errors into GraphqlFailure; used by add-repo --gql in
      ## @GraphQLApi(callAdapter: …). Default: AppGraphqlCallAdapter.
      # graphql_call_adapter_name: AppGraphqlCallAdapter

    ## true: init and create-foundation replace existing analysis_options.yaml
    ## files with the generated ones. false: existing files are kept.
    ## Default: true.
    overwrite_analysis_options: true

    ## Monorepo only. true: apps and packages include the workspace root's
    ## analysis_options.yaml. false: the nearest project's. Default: true.
    use_root_analysis: true
''';
}
