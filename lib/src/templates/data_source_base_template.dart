import '../functions/shared/entity_type.dart';
import '../functions/shared/sort_imports.dart';

String dataSourceBaseTemplate(
  String className,
  String repoName,
  String utilsImport,
  EntityType type, {
  bool addSample = false,
}) {
  // entity_type: domain parses straight into the entity.
  final domain = type == EntityType.domain;
  final result =
      'TaskEither<Failure, $className${domain ? 'Entity' : 'ResponseModel'}>';
  final resultImport = domain
      ? "import '../../domain/entities/${repoName}_entity.dart';"
      : "import '../models/response/${repoName}_response_model.dart';";

  return addSample
      ? '''
${sortImports(["import 'package:fpdart/fpdart.dart';", "import '$utilsImport';"])}

${sortImports([resultImport, "import '../models/requests/${repoName}_request_model.dart';"])}

abstract interface class ${className}DataSourceBase {
  $result get$className(String? q);
  $result post$className(${className}RequestModel? requestModel);
}
'''
      : '''
abstract interface class ${className}DataSourceBase {
}
''';
}
