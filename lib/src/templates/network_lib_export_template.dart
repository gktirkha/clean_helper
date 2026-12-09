/// [prefix] leads from the barrel back to `lib/` (see `packageBarrelPrefix`).
/// With [graphql], also `GraphqlDIKeys` (and, with [auth],
/// `GraphqlAuthInterceptor`).
String networkLibExportTemplate(
  String prefix, {
  required bool auth,
  bool graphql = false,
}) {
  final exports = [
    "export '${prefix}src/di/di_initializer.module.dart';",
    if (graphql && auth)
      "export '${prefix}src/graphql/graphql_auth_interceptor.dart';",
    if (graphql) "export '${prefix}src/graphql/graphql_di_keys.dart';",
    if (auth) "export '${prefix}src/interceptors/auth_interceptor.dart';",
    "export '${prefix}src/models/network_config.dart';",
    "export '${prefix}src/network_di_keys.dart';",
  ];
  return '${exports.join('\n')}\n';
}
