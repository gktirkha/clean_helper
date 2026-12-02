import 'dart:io';

import '../../templates/entity_template.dart';
import '../shared/entity_type.dart';
import '../shared/pascal_case.dart';
import '../shared/write_file.dart';

void generateEntityFile(String dir, String name, EntityType type) {
  final path = '$dir/${name}_entity.dart';

  writeFile(path, entityTemplate(pascalCase(name), name, type));
  stdout.writeln('  📄 $path');
}
