import '../functions/shared/entity_type.dart';

/// A freezed JSON model named `<className><suffix>` in `<fileName>.dart`, for
/// the `<className>Entity` at [entityImport]. With [EntityType.implements] it
/// implements the entity; with [EntityType.mapping] it gets a `toEntity()`
/// extension. Not used with [EntityType.domain] (no model).
String modelTemplate(
  String className,
  String fileName,
  String entityImport,
  EntityType type, {
  String suffix = 'Model',
}) {
  final model = '$className$suffix';
  final entity = '${className}Entity';
  final implements = type == EntityType.implements ? ' implements $entity' : '';
  final mapper = type == EntityType.mapping
      ? '''

/// Maps the API shape to the domain entity. Add the fields as both grow.
extension ${model}Mapper on $model {
  $entity toEntity() => const $entity();
}
'''
      : '';

  return '''
import 'package:freezed_annotation/freezed_annotation.dart';

import '$entityImport';

part '$fileName.freezed.dart';
part '$fileName.g.dart';

@freezed
sealed class $model with _\$$model$implements {
  const factory $model() = _$model;

  factory $model.fromJson(Map<String, dynamic> json) =>
      _\$${model}FromJson(json);
}
$mapper''';
}
