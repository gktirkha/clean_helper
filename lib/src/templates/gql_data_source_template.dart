import '../functions/shared/camel_case.dart';
import '../functions/shared/entity_type.dart';
import '../functions/shared/sort_imports.dart';

/// `gql_<repo>_data_source.dart`: a dio_graphql API on the network package's
/// `@Named(GraphqlDIKeys.dio)` Dio, adapted by the app's GraphQL call
/// adapter ([callAdapter]). With [addSample], a query and a mutation named
/// after the repo implement the base's sample methods.
String gqlDataSourceTemplate(
  String repoClass,
  String baseClass,
  String implClass,
  String repoName,
  String utilsImport,
  String networkImport,
  EntityType type, {
  String callAdapter = 'AppGraphqlCallAdapter',
  bool addSample = false,
}) {
  // entity_type: domain parses straight into the entity.
  final domain = type == EntityType.domain;
  final result =
      'TaskEither<Failure, $repoClass${domain ? 'Entity' : 'ResponseModel'}>';
  final resultImport = domain
      ? "import '../../domain/entities/${repoName}_entity.dart';"
      : "import '../models/response/${repoName}_response_model.dart';";
  final field = camelCase(repoName);

  final imports = sortImports([
    "import 'package:dio/dio.dart';",
    "import 'package:dio_graphql/dio_graphql.dart';",
    if (addSample) "import 'package:fpdart/fpdart.dart';",
    "import 'package:injectable/injectable.dart';",
    "import '$networkImport';",
    if (addSample) "import '$utilsImport';",
  ]);

  final relative = sortImports([
    "import '../../../../core/network/adapters/app_graphql_call_adapter.dart';",
    if (addSample)
      "import '../models/requests/${repoName}_request_model.dart';",
    if (addSample) resultImport,
    "import '${repoName}_data_source_base.dart';",
  ]);

  final sample = addSample
      ? '''


  @override
  @Query('$field')
  $result get$repoClass(String? q);

  @override
  @Mutation('$field')
  $result post$repoClass(${repoClass}RequestModel? requestModel);'''
      : '';

  return '''
$imports

$relative

part 'gql_${repoName}_data_source.g.dart';

@GraphQLApi(callAdapter: $callAdapter)
@Injectable(as: $baseClass)
abstract class $implClass implements $baseClass {
  @factoryMethod
  factory $implClass(
    @Named(GraphqlDIKeys.dio) Dio dio, {
    ParseErrorLogger? errorLogger,
  }) = _$implClass;$sample
}
''';
}
