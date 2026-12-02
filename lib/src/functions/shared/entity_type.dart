import 'abort.dart';
import 'package_configs.dart';

/// How a domain entity relates to its data model
/// (`clean-helper.entity_type`).
enum EntityType {
  /// Abstract entity in `domain/`; the freezed model in `data/` implements
  /// it and is returned as the entity. The default.
  implements,

  /// Plain freezed entity in `domain/`; the freezed JSON model in `data/`
  /// has a `toEntity()` extension the repository maps with.
  mapping,

  /// Freezed entity with `fromJson` in `domain/`; there is no model, and
  /// datasources (Retrofit) parse and return the entity directly.
  domain,
}

/// [entityTypeConfig] as an [EntityType]; aborts on an unknown value.
EntityType resolveEntityType() {
  final value = entityTypeConfig?.toLowerCase();
  if (value == null) return EntityType.implements;
  for (final type in EntityType.values) {
    if (type.name == value) return type;
  }
  abort(
    'Unknown clean-helper.entity_type "$entityTypeConfig". '
    'Use ${EntityType.values.map((t) => t.name).join(', ')}.',
  );
}
