import 'dart:io';

import '../../templates/app_graphql_auth_interceptor_template.dart';
import '../../templates/app_graphql_call_adapter_template.dart';
import '../../templates/core_api_paths_template.dart';
import '../../templates/graphql_config_module_template.dart';
import '../../templates/graphql_failure_template.dart';
import '../../templates/test_environment_graphql_config_module_template.dart';
import '../shared/write_file.dart';

/// The app's side of the GraphQL client: `ApiPaths.graphqlUrl` (added to an
/// existing `ApiPaths` too), `GraphqlFailure`, the dio_graphql call adapter
/// ([callAdapterName]), with [auth] the `AppGraphqlAuthInterceptor`, and the
/// `GraphqlConfigModule` registering the GraphQL `NetworkConfig`.
void generateGraphqlAppFiles(
  String networkImport,
  String utilsImport, {
  required String callAdapterName,
  required bool auth,
}) {
  const apiPaths = 'lib/core/network/constants/api_paths.dart';
  final apiPathsFile = File(apiPaths);
  if (!apiPathsFile.existsSync()) {
    writeFile(apiPaths, coreApiPathsTemplate(graphql: true));
  } else {
    final content = apiPathsFile.readAsStringSync();
    final lastBrace = content.lastIndexOf('}');
    if (!content.contains('graphqlUrl') && lastBrace != -1) {
      overwriteFile(
        apiPaths,
        '${content.substring(0, lastBrace)}'
        '$graphqlUrlConstant\n'
        '${content.substring(lastBrace)}',
      );
    }
  }

  writeFile(
    'lib/core/network/failures/graphql_failure.dart',
    graphqlFailureTemplate(utilsImport),
  );
  writeFile(
    'lib/core/network/adapters/app_graphql_call_adapter.dart',
    appGraphqlCallAdapterTemplate(callAdapterName, utilsImport),
  );
  if (auth) {
    writeFile(
      'lib/core/network/interceptors/app_graphql_auth_interceptor.dart',
      appGraphqlAuthInterceptorTemplate(networkImport),
    );
  }
  writeFile(
    'lib/core/network/di/graphql_config_module.dart',
    graphqlConfigModuleTemplate(networkImport, auth: auth),
  );
  writeFile(
    'lib/core/network/di/test_environment_graphql_config_module.dart',
    testEnvironmentGraphqlConfigModuleTemplate(networkImport),
  );
  stdout.writeln('🔷 App GraphQL files generated');
}
