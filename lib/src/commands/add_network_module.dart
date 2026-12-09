import 'dart:io';

import '../functions/add_network_module/add_graphql_to_network_package.dart';
import '../functions/add_network_module/generate_graphql_app_files.dart';
import '../functions/add_network_module/generate_network_app_files.dart';
import '../functions/add_network_module/install_network_dependencies.dart';
import '../functions/add_network_module/patch_di_initializer.dart';
import '../functions/add_network_module/patch_dio_lens_init.dart';
import '../functions/init/add_packages_workspace.dart';
import '../functions/init/generate_network_package.dart';
import '../functions/init/run_build_runner.dart';
import '../functions/init/run_dart_format.dart';
import '../functions/init/sort_pubspec_deps.dart';
import '../functions/shared/ensure_pubspec.dart';
import '../functions/shared/package_configs.dart';
import '../functions/shared/pascal_case.dart';
import '../functions/shared/resolve_call_adapter_name.dart';
import '../functions/shared/resolve_graphql_call_adapter_name.dart';
import '../functions/shared/resolve_network_module_name.dart';
import '../functions/shared/resolve_network_package.dart';
import '../functions/shared/resolve_packages_dir.dart';
import '../functions/shared/resolve_utils_package.dart';
import '../functions/shared/write_package_analysis_options.dart';

/// Creates the network package in `packages/<network>` (unless `create:
/// false` or it already exists) and wires the app to it: `ApiPaths`,
/// `ErrorModel`, `ApiFailure`, the call adapter, `AppAuthInterceptor` (with
/// `auth_interceptor`), `NetworkConfigModule`, the package module in
/// `di_initializer.dart`, and `DioLens.init`. With
/// `foundation.network.graphql`, also the GraphQL Dio in the package (added
/// to an existing package too) and the app's GraphQL config module, call
/// adapter and failure.
void addNetworkModule({bool runBuildRunnerAfter = true}) {
  ensurePubspec();

  stdout.writeln('🌐 Setting up network layer...');

  final network = resolveNetworkPackage();
  final auth = networkAuthInterceptorConfig;
  final graphql = networkGraphqlConfig;
  final moduleName = resolveNetworkModuleName(network);
  final packagesDir = resolvePackagesDir();
  final packageDir = '$packagesDir/${network.name}';

  final utils = resolveUtilsPackage();

  final createPackage =
      network.create && !File('$packageDir/pubspec.yaml').existsSync();
  if (createPackage) {
    generateNetworkPackage(
      network,
      moduleName: moduleName,
      auth: auth,
      parentDir: packagesDir,
      graphql: graphql,
    );
    addPackagesWorkspace([packageDir]);
  } else if (graphql &&
      network.create &&
      File('$packageDir/pubspec.yaml').existsSync() &&
      !File('$packageDir/lib/src/graphql/graphql_di_keys.dart').existsSync()) {
    addGraphqlToNetworkPackage(
      network,
      moduleName: moduleName,
      auth: auth,
      parentDir: packagesDir,
    );
  }

  writePackageAnalysisOptions([packageDir]);
  generateNetworkAppFiles(
    network.import,
    utils.import,
    callAdapterName: resolveCallAdapterName(),
    auth: auth,
  );
  if (graphql) {
    generateGraphqlAppFiles(
      network.import,
      utils.import,
      callAdapterName: resolveGraphqlCallAdapterName(),
      auth: auth,
    );
  }
  installNetworkDependencies(network.name, graphql: graphql);
  patchDiInitializer(
    network.import,
    '${pascalCase(network.name)}PackageModule',
  );
  patchDioLensInit();
  if (createPackage) sortPubspecDeps('$packageDir/pubspec.yaml');
  runDartFormat();

  if (runBuildRunnerAfter) {
    if (Directory(packageDir).existsSync()) {
      runBuildRunner(workingDirectory: packageDir);
    }
    runBuildRunner();
  }

  stdout.writeln('✅ Network layer ready.');
  if (auth) {
    stdout.writeln(
      '   Fill in the TODOs in '
      'lib/core/network/interceptors/app_auth_interceptor.dart'
      '${graphql ? ' and app_graphql_auth_interceptor.dart' : ''}',
    );
  }
  if (graphql) {
    stdout.writeln(
      '   Set your GraphQL endpoint in ApiPaths.graphqlUrl '
      '(lib/core/network/constants/api_paths.dart)',
    );
  }
}
