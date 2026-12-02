import 'dart:io';

import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';
import '../../templates/rest_data_source_template.dart';

void generateRestDataSource(
  String dataDir,
  String feature,
  String repoName,
  String utilsImport,
  EntityType type, {
  String callAdapter = 'RetrofitCallAdapter',
  bool addSample = false,
}) {
  final featureClass = pascalCase(feature);
  final repoClass = pascalCase(repoName);
  final baseClass = '${repoClass}DataSourceBase';
  final implClass = 'Rest${repoClass}DataSource';
  final path = '$dataDir/datasources/rest_${repoName}_data_source.dart';

  writeFile(
    path,
    restDataSourceTemplate(
      featureClass,
      repoClass,
      baseClass,
      implClass,
      feature,
      repoName,
      utilsImport,
      type,
      callAdapter: callAdapter,
      addSample: addSample,
    ),
  );
  stdout.writeln('  📄 $path');
}
