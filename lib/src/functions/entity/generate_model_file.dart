import 'dart:io';

import '../../templates/model_template.dart';
import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';

void generateModelFile(
  String dir,
  String name,
  String entityImport,
  EntityType type,
) {
  final path = '$dir/${name}_model.dart';

  writeFile(
    path,
    modelTemplate(pascalCase(name), '${name}_model', entityImport, type),
  );
  stdout.writeln('  📄 $path');
}
