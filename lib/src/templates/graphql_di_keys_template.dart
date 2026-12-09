import '../functions/shared/camel_case.dart';

/// `lib/src/graphql/graphql_di_keys.dart` in the network package: names of
/// the GraphQL `NetworkConfig` the app registers, its `BaseOptions`
/// (prefixed with the package name, like `NetworkDIKeys.baseOptions`) and
/// the GraphQL Dio instances. `noAuthDio` exists only with [auth].
String graphqlDiKeysTemplate(String packageName, {required bool auth}) {
  final prefix = camelCase(packageName);
  final noAuthDio = auth
      ? "\n  static const String noAuthDio = 'noAuthGraphqlDio';"
      : '';
  return '''
sealed class GraphqlDIKeys {
  static const String config = '${prefix}GraphqlConfig';
  static const String baseOptions = '${prefix}GraphqlBaseOptions';
  static const String dio = 'graphqlDio';$noAuthDio
}
''';
}
