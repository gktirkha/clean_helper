import 'dart:io';

import '../../templates/gql_data_source_template.dart';
import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';

/// Writes `<dataDir>/datasources/gql_<repoName>_data_source.dart`, the
/// dio_graphql implementation of `<Repo>DataSourceBase`.
void generateGqlDataSource(
  String dataDir,
  String repoName,
  String utilsImport,
  String networkImport,
  EntityType type, {
  String callAdapter = 'AppGraphqlCallAdapter',
  bool addSample = false,
}) {
  final repoClass = pascalCase(repoName);
  final path = '$dataDir/datasources/gql_${repoName}_data_source.dart';

  writeFile(
    path,
    gqlDataSourceTemplate(
      repoClass,
      '${repoClass}DataSourceBase',
      'Gql${repoClass}DataSource',
      repoName,
      utilsImport,
      networkImport,
      type,
      callAdapter: callAdapter,
      addSample: addSample,
    ),
  );
  stdout.writeln('  📄 $path');
}
