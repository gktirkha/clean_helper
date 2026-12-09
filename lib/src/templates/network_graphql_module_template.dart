/// `lib/src/di/<network>_graphql_module.dart`: [moduleName] registers the
/// GraphQL `BaseOptions` from the app's `@Named(GraphqlDIKeys.config)`
/// `NetworkConfig`, `GraphqlLogger` as dio_graphql's `ParseErrorLogger`, and
/// `@Named(GraphqlDIKeys.dio)` Dio with Dio Lens. With [auth], that Dio gets
/// the app's `GraphqlAuthInterceptor` and a `@Named(GraphqlDIKeys.noAuthDio)`
/// Dio without it is added. Kept apart from the REST module so it can be
/// added to an existing package.
String networkGraphqlModuleTemplate(String moduleName, {required bool auth}) {
  final imports = [
    "import 'package:dio/dio.dart';",
    "import 'package:dio_graphql/dio_graphql.dart' show ParseErrorLogger;",
    "import 'package:dio_lens/dio_lens.dart';",
    "import 'package:injectable/injectable.dart';",
    '',
    if (auth) "import '../graphql/graphql_auth_interceptor.dart';",
    "import '../graphql/graphql_di_keys.dart';",
    "import '../graphql/graphql_logger.dart';",
    "import '../models/network_config.dart';",
  ].join('\n');

  final dio = auth
      ? '''
  @lazySingleton
  @Named(GraphqlDIKeys.dio)
  Dio graphqlDio(
    GraphqlAuthInterceptor authInterceptor,
    @Named(GraphqlDIKeys.baseOptions) BaseOptions baseOptions,
  ) {
    final dio = Dio(baseOptions);
    dio.interceptors.addAll([
      authInterceptor,
      DioLensInterceptor(dio: dio, name: GraphqlDIKeys.dio),
    ]);
    return dio;
  }

  @lazySingleton
  @Named(GraphqlDIKeys.noAuthDio)
  Dio noAuthGraphqlDio(
    @Named(GraphqlDIKeys.baseOptions) BaseOptions baseOptions,
  ) {
    final dio = Dio(baseOptions);
    dio.interceptors.add(
      DioLensInterceptor(dio: dio, name: GraphqlDIKeys.noAuthDio),
    );
    return dio;
  }'''
      : '''
  @lazySingleton
  @Named(GraphqlDIKeys.dio)
  Dio graphqlDio(@Named(GraphqlDIKeys.baseOptions) BaseOptions baseOptions) {
    final dio = Dio(baseOptions);
    dio.interceptors.add(DioLensInterceptor(dio: dio, name: GraphqlDIKeys.dio));
    return dio;
  }''';

  return '''
$imports

/// Requires the host app to register a `@Named(GraphqlDIKeys.config)`
/// [NetworkConfig], whose `baseUrl` is the GraphQL endpoint.
@module
abstract class $moduleName {
  @lazySingleton
  @Named(GraphqlDIKeys.baseOptions)
  BaseOptions graphqlBaseOptions(
    @Named(GraphqlDIKeys.config) NetworkConfig config,
  ) => BaseOptions(
    baseUrl: config.baseUrl,
    connectTimeout: config.connectTimeout,
    receiveTimeout: config.receiveTimeout,
    sendTimeout: config.sendTimeout,
    headers: config.headers,
  );

  @LazySingleton(as: ParseErrorLogger)
  GraphqlLogger get graphqlLogger => GraphqlLogger();

$dio
}
''';
}
