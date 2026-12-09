import '../functions/shared/sort_imports.dart';

/// `lib/core/network/di/graphql_config_module.dart`: registers the
/// `@Named(GraphqlDIKeys.config)` `NetworkConfig` the network package's
/// GraphQL Dio needs and, with [auth], the app's `GraphqlAuthInterceptor`.
String graphqlConfigModuleTemplate(String networkImport, {required bool auth}) {
  final authInterceptor = auth
      ? '''


  @lazySingleton
  GraphqlAuthInterceptor graphqlAuthInterceptor(
    @Named(GraphqlDIKeys.noAuthDio) Dio noAuthDio,
  ) => AppGraphqlAuthInterceptor(noAuthDio: noAuthDio);'''
      : '';

  return '''
import 'dart:io';

${sortImports([if (auth) "import 'package:dio/dio.dart';", "import '$networkImport';", "import 'package:injectable/injectable.dart';", "import 'package:package_info_plus/package_info_plus.dart';"])}

${sortImports(["import '../constants/api_paths.dart';", if (auth) "import '../interceptors/app_graphql_auth_interceptor.dart';"])}

@module
abstract class GraphqlConfigModule {
  @dev
  @prod
  @lazySingleton
  @Named(GraphqlDIKeys.config)
  NetworkConfig graphqlConfig(PackageInfo packageInfo) => NetworkConfig(
    baseUrl: ApiPaths.graphqlUrl,
    headers: {
      'User-Agent':
          '\${packageInfo.appName}-\${Platform.operatingSystem}/\${packageInfo.version}+\${packageInfo.buildNumber}',
    },
  );$authInterceptor
}
''';
}
