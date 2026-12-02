import 'dart:io';

import '../../templates/response_model_template.dart';
import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';

/// The sample response model; not generated with [EntityType.domain], where
/// the datasource returns the entity.
void generateResponseModel(String dataDir, String repoName, EntityType type) {
  final path = '$dataDir/models/response/${repoName}_response_model.dart';

  writeFile(path, responseModelTemplate(pascalCase(repoName), repoName, type));
  stdout.writeln('  📄 $path');
}
