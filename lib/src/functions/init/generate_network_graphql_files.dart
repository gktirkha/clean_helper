import 'dart:io';

import '../../templates/graphql_auth_interceptor_template.dart';
import '../../templates/graphql_di_keys_template.dart';
import '../../templates/graphql_logger_template.dart';
import '../../templates/network_graphql_module_template.dart';
import '../shared/package_configs.dart';
import '../shared/write_file.dart';

/// The network package's GraphQL client in `<parentDir>/<name>`:
/// `GraphqlDIKeys`, `GraphqlLogger`, with [auth] the abstract
/// `GraphqlAuthInterceptor`, and the `@module` registering the GraphQL Dio.
/// The module class is [moduleName] with `Module` replaced by
/// `GraphqlModule`. Separate files, so `add-network-module` can add them to
/// an existing package.
void generateNetworkGraphqlFiles(
  PackageConfig package, {
  required String moduleName,
  required bool auth,
  required String parentDir,
}) {
  final dir = '$parentDir/${package.name}';
  final graphqlModuleName =
      '${moduleName.replaceFirst(RegExp(r'Module$'), '')}GraphqlModule';

  overwriteFile(
    '$dir/lib/src/graphql/graphql_di_keys.dart',
    graphqlDiKeysTemplate(package.name, auth: auth),
  );
  overwriteFile(
    '$dir/lib/src/graphql/graphql_logger.dart',
    graphqlLoggerTemplate(package.name),
  );
  if (auth) {
    overwriteFile(
      '$dir/lib/src/graphql/graphql_auth_interceptor.dart',
      graphqlAuthInterceptorTemplate(),
    );
  }
  overwriteFile(
    '$dir/lib/src/di/${package.name}_graphql_module.dart',
    networkGraphqlModuleTemplate(graphqlModuleName, auth: auth),
  );
  stdout.writeln('🔷 GraphQL client added to ${package.name}');
}
