# Command: add-entity

**Entry point:** `lib/src/commands/add_entity.dart` → `addEntity(args, {runBuildRunnerAfter})`
**Runner:** `AddEntityCommand`

## Usage

```bash
clean-helper add-entity <feature|core> <entity_name> [folder]
clean-helper add-entity home invoice
clean-helper add-entity home invoice requests
clean-helper add-entity core error
```

## Output

| Scope | Entity | Model |
|---|---|---|
| `<feature>` | `lib/features/<f>/domain/entities/<n>_entity.dart` | `lib/features/<f>/data/models/[<folder>/]<n>_model.dart` |
| `core` | `lib/core/domain/entities/<n>_entity.dart` | `lib/core/data/models/[<folder>/]<n>_model.dart` |

- Both are shaped by `resolveEntityType()` (`shared/entity_type.dart`, from `clean-helper.entity_type`, read in `loadPackageConfigs()` into `entityTypeConfig`; unknown values abort):

| `EntityType` | Entity (`entityTemplate(className, name, type)`) | Model (`modelTemplate(className, fileName, entityImport, type, {suffix})`) |
|---|---|---|
| `implements` (default) | `abstract class <N>Entity {}` | `@freezed sealed class <N>Model … implements <N>Entity`, with `fromJson` |
| `mapping` | `@freezed` entity, `.freezed.dart` part only | `@freezed` model with `fromJson` + `extension <N>ModelMapper on <N>Model { <N>Entity toEntity() => const <N>Entity(); }` |
| `domain` | `@freezed` entity with `fromJson` (`.freezed.dart` + `.g.dart`) | not generated (`⏭  No model (entity_type: domain)…`) |

- The model's relative import of the entity is one level deeper when a `folder` is given.

Then it runs `runDartFormat()` and `runBuildRunner()`. Both files use `writeFile`.
