import '../functions/shared/sort_imports.dart';

/// `lib/core/network/di/test_environment_graphql_config_module.dart`: `@test`
/// stand-in for `GraphqlConfigModule`'s named `NetworkConfig`.
String testEnvironmentGraphqlConfigModuleTemplate(String networkImport) =>
    '''
${sortImports(["import '$networkImport';", "import 'package:injectable/injectable.dart';"])}

/// `@test` counterparts of the `@dev` / `@prod` registrations in
/// `GraphqlConfigModule`, used when DI is initialised with
/// `environment: Environment.test`.
@module
abstract class TestEnvironmentGraphqlConfigModule {
  @test
  @lazySingleton
  @Named(GraphqlDIKeys.config)
  NetworkConfig get graphqlConfig =>
      const NetworkConfig(baseUrl: 'http://localhost/graphql');
}
''';
