import '../../templates/network_lib_export_template.dart';
import '../init/generate_network_graphql_files.dart';
import '../shared/fvm_exec.dart';
import '../shared/package_barrel_path.dart';
import '../shared/package_barrel_prefix.dart';
import '../shared/package_configs.dart';
import '../shared/run_command.dart';
import '../shared/write_file.dart';

/// Adds the GraphQL client to a network package created without it, when
/// `foundation.network.graphql` is turned on later: the GraphQL files, the
/// barrel (tool-owned) and the dio_graphql dependency.
void addGraphqlToNetworkPackage(
  PackageConfig package, {
  required String moduleName,
  required bool auth,
  required String parentDir,
}) {
  generateNetworkGraphqlFiles(
    package,
    moduleName: moduleName,
    auth: auth,
    parentDir: parentDir,
  );
  overwriteFile(
    packageBarrelPath(package, parentDir),
    networkLibExportTemplate(
      packageBarrelPrefix(package),
      auth: auth,
      graphql: true,
    ),
  );
  runCommand([
    ...fvmExec('flutter'),
    'pub',
    'add',
    'dio_graphql',
  ], workingDirectory: '$parentDir/${package.name}');
}
