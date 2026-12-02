import 'dart:io';

import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';
import '../../templates/data_source_base_template.dart';

void generateDataSourceBase(
  String dataDir,
  String repoName,
  String utilsImport,
  EntityType type, {
  bool addSample = false,
}) {
  final className = pascalCase(repoName);
  final path = '$dataDir/datasources/${repoName}_data_source_base.dart';

  writeFile(
    path,
    dataSourceBaseTemplate(
      className,
      repoName,
      utilsImport,
      type,
      addSample: addSample,
    ),
  );
  stdout.writeln('  📄 $path');
}
