import '../functions/shared/entity_type.dart';

/// The domain entity for [type]: abstract (`implements`), freezed
/// (`mapping`) or freezed with `fromJson` (`domain`).
String entityTemplate(String className, String name, EntityType type) =>
    switch (type) {
      EntityType.implements =>
        '''
abstract class ${className}Entity {}
''',
      EntityType.mapping =>
        '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${name}_entity.freezed.dart';

@freezed
sealed class ${className}Entity with _\$${className}Entity {
  const factory ${className}Entity() = _${className}Entity;
}
''',
      EntityType.domain =>
        '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${name}_entity.freezed.dart';
part '${name}_entity.g.dart';

@freezed
sealed class ${className}Entity with _\$${className}Entity {
  const factory ${className}Entity() = _${className}Entity;

  factory ${className}Entity.fromJson(Map<String, dynamic> json) =>
      _\$${className}EntityFromJson(json);
}
''',
    };
