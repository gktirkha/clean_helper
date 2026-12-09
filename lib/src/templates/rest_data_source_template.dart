import '../functions/shared/camel_case.dart';
import '../functions/shared/entity_type.dart';
import '../functions/shared/sort_imports.dart';

String restDataSourceTemplate(
  String featureClass,
  String repoClass,
  String baseClass,
  String implClass,
  String feature,
  String repoName,
  String utilsImport,
  EntityType type, {
  String callAdapter = 'RetrofitCallAdapter',
  bool addSample = false,
}) {
  // entity_type: domain parses straight into the entity.
  final domain = type == EntityType.domain;
  final result =
      'TaskEither<Failure, $repoClass${domain ? 'Entity' : 'ResponseModel'}>';
  final resultImport = domain
      ? "import '../../domain/entities/${repoName}_entity.dart';"
      : "import '../models/response/${repoName}_response_model.dart';";

  // The call adapter is the app's (lib/core/network/adapters/); Failure
  // comes from the utils package.
  final imports = sortImports([
    "import 'package:dio/dio.dart';",
    if (addSample) "import 'package:fpdart/fpdart.dart';",
    "import 'package:injectable/injectable.dart';",
    "import 'package:retrofit/retrofit.dart';",
    // Failure is only used by the sample methods.
    if (addSample) "import '$utilsImport';",
  ]);

  final factory = '''
  @factoryMethod
  factory $implClass(Dio dio, {ParseErrorLogger? errorLogger}) = _$implClass;''';

  return addSample
      ? '''
$imports

${sortImports(["import '../../../../core/network/adapters/app_call_adapter.dart';", "import '../constants/${feature}_api_paths.dart';", "import '../models/requests/${repoName}_request_model.dart';", resultImport, "import '${repoName}_data_source_base.dart';"])}

part 'rest_${repoName}_data_source.g.dart';

@RestApi(callAdapter: $callAdapter)
@Injectable(as: $baseClass)
abstract class $implClass implements $baseClass {
$factory

  @override
  @GET(${featureClass}ApiPaths.${camelCase(repoName)})
  $result get$repoClass(@Query('q') String? q);

  @override
  @POST(${featureClass}ApiPaths.${camelCase(repoName)})
  $result post$repoClass(@Body() ${repoClass}RequestModel? requestModel);
}
'''
      : '''
$imports

import '../../../../core/network/adapters/app_call_adapter.dart';
import '${repoName}_data_source_base.dart';

part 'rest_${repoName}_data_source.g.dart';

@RestApi(callAdapter: $callAdapter)
@Injectable(as: $baseClass)
abstract class $implClass implements $baseClass {
$factory
}
''';
}
