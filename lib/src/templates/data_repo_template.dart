import '../functions/shared/camel_case.dart';
import '../functions/shared/entity_type.dart';
import '../functions/shared/sort_imports.dart';

String dataRepoTemplate(
  String className,
  String repositoryClass,
  String implClass,
  String dataSourceClass,
  String dataSourceField,
  String repoName,
  String utilsImport,
  EntityType type, {
  bool addSample = false,
}) {
  // implements / domain: the datasource's TaskEither is returned as-is
  // (covariant in its value). mapping: each model is mapped to the entity.
  final result = 'TaskEither<Failure, ${className}Entity>';
  final mapping = type == EntityType.mapping;
  final toEntity = mapping ? '\n        .map((model) => model.toEntity())' : '';
  final mapperImport = mapping
      ? "import '../models/response/${repoName}_response_model.dart';\n"
      : '';

  return addSample
      ? '''
${sortImports(["import 'package:fpdart/fpdart.dart';", "import 'package:injectable/injectable.dart';", "import '$utilsImport';"])}

import '../../domain/entities/${repoName}_entity.dart';
import '../../domain/params/get_${repoName}_params.dart';
import '../../domain/params/post_${repoName}_params.dart';
import '../../domain/repositories/${repoName}_repository.dart';
import '../datasources/${repoName}_data_source_base.dart';
$mapperImport
@LazySingleton(as: $repositoryClass)
class $implClass implements $repositoryClass {
  $implClass({required this.$dataSourceField});

  final $dataSourceClass $dataSourceField;

  @override
  $result get$className(Get${className}Params params) {
    return $dataSourceField.get$className(params.get${className}Query)$toEntity;
  }

  @override
  $result post$className(Post${className}Params params) {
    return $dataSourceField.post$className(.new(p1: params.post${className}Param1))$toEntity;
  }
}
'''
      : '''
import 'package:injectable/injectable.dart';

import '../../domain/repositories/${repoName}_repository.dart';
import '../datasources/${repoName}_data_source_base.dart';

@LazySingleton(as: $repositoryClass)
class $implClass implements $repositoryClass {
  $implClass({required $dataSourceClass ${camelCase(repoName)}DataSourceBase})
    : $dataSourceField = ${camelCase(repoName)}DataSourceBase;

  final $dataSourceClass $dataSourceField;
}
''';
}
