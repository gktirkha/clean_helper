import '../functions/shared/entity_type.dart';
import 'model_template.dart';

/// The `add-repo --add-sample` response model (`<Repo>ResponseModel` in
/// `data/models/response/`). Not used with [EntityType.domain].
String responseModelTemplate(
  String className,
  String repoName,
  EntityType type,
) => modelTemplate(
  className,
  '${repoName}_response_model',
  '../../../domain/entities/${repoName}_entity.dart',
  type,
  suffix: 'ResponseModel',
);
