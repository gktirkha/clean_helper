# Command: add-repo

**Entry point:** `lib/src/commands/add_repo.dart` → `addRepo(args, {runBuildRunnerAfter, noDataSource, rest, gql, addSample})`
**Runner:** `AddRepoCommand` — flags `--rest`, `--gql`, `--no-data-source`, `--add-sample`

## Usage

```bash
clean-helper add-repo <feature> <repo_name> [--add-sample] [--rest|--gql|--no-data-source]
```

Feature scope only; use `add-entity core …` for core models. Both names are lower-cased.

## Resolution — at the top of `addRepo`

| Value | Source |
|---|---|
| `utilsImport` | `resolveUtilsPackage().import` |
| `dataSource` | `resolveDataSource(rest:, gql:)` — the flag, else `clean-helper.default_data_source`, else `rest`; both flags abort |
| `isSetUp` | REST: `lib/core/network/di/network_config_module.dart` exists; GraphQL: `lib/core/network/di/graphql_config_module.dart` (both written by `add-network-module`, the second only with `foundation.network.graphql`) |
| `generateRest` / `generateGql` | `!noDataSource && isSetUp` and the matching `dataSource` |
| call adapter name | REST `resolveCallAdapterName()` (default `AppCallAdapter`); GraphQL `resolveGraphqlCallAdapterName()` (default `AppGraphqlCallAdapter`) |
| network import | `resolveNetworkPackage().import`, for `GraphqlDIKeys` (GraphQL only) |

## Output

```
lib/features/<f>/domain/entities/<r>_entity.dart                  always
lib/features/<f>/domain/repositories/<r>_repository.dart           always (empty interface without --add-sample)
lib/features/<f>/data/datasources/<r>_data_source_base.dart        always (empty interface without --add-sample)
lib/features/<f>/data/repositories/<r>_repository_impl.dart        always — @LazySingleton(as: <R>Repository)
lib/features/<f>/domain/params/{get,post}_<r>_params.dart          --add-sample
lib/features/<f>/domain/use_cases/{get,post}_<r>_use_case.dart     --add-sample
lib/features/<f>/data/models/requests/<r>_request_model.dart       --add-sample — @JsonSerializable
lib/features/<f>/data/models/response/<r>_response_model.dart      --add-sample, not with entity_type: domain — modelTemplate(suffix: 'ResponseModel')
lib/features/<f>/data/constants/<f>_api_paths.dart                 REST — static const <camelRepo> = '/api/<kebab-feature>/'
lib/features/<f>/data/datasources/rest_<r>_data_source.dart        REST — @RestApi(callAdapter: …), @Injectable(as: <R>DataSourceBase)
lib/features/<f>/data/datasources/gql_<r>_data_source.dart         GraphQL — @GraphQLApi(callAdapter: …), @Injectable(as: <R>DataSourceBase)
```

`Gql<R>DataSource`'s factory is `factory Gql<R>DataSource(@Named(GraphqlDIKeys.dio) Dio dio, {ParseErrorLogger? errorLogger})` (dio_graphql's `ParseErrorLogger`, registered as `GraphqlLogger`). With `--add-sample`, `get<R>` is `@Query('<camelRepo>')` and `post<R>` `@Mutation('<camelRepo>')`; no API paths are written for GraphQL.

## Return types (`--add-sample`)

| Layer | Returns |
|---|---|
| datasource base / REST | `TaskEither<Failure, <R>ResponseModel>` |
| domain repo | `TaskEither<Failure, <R>Entity>` |
| repo impl | same, **not** `async`; returns the datasource's value directly (covariant) |
| use cases | `TaskEither<…>`; `import 'package:fpdart/fpdart.dart' show TaskEither;`, `UseCaseBase` from the utils import; constructor `({required this._<camel>Repository})` |

## Generated-code rules

- Package imports go through `sortImports`. The call adapter is imported relatively from `../../../../core/network/adapters/app_call_adapter.dart`; `Failure` comes from the utils import.
- Multi-word repo names use `camelCase` identifiers: `HomeApiPaths.userAccount`, `userAccountRepository`.
- The factory is `factory Rest<R>DataSource(Dio dio, {ParseErrorLogger? errorLogger})`; the network package registers the logger.
- Retrofit is imported as `package:retrofit/retrofit.dart`.

## Logging

- `--no-data-source` → `⏭  Skipping the datasource (--no-data-source).`
- REST without `network_config_module.dart` → a `⚠️` line pointing at `add-network-module`.
- GraphQL without `graphql_config_module.dart` → a `⚠️` line pointing at `foundation.network.graphql` and `add-network-module`.
- No `--add-sample` → `⏭  Skipping request/response models (--add-sample not set).`

## API paths

`generateApiPaths` writes `<f>_api_paths.dart` for the first repo in a feature. For later repos it adds `static const String <camelRepo> = '/api/<kebab-feature>/';` before the class's closing brace, and skips the change if the constant is already there.

## `entity_type`

`resolveEntityType()` is passed to `generateEntityFile`, `generateDataSourceBase`, `generateResponseModel`, `generateDataRepo`, `generateRestDataSource` and `generateGqlDataSource`:

- `implements`: the datasources return `<R>ResponseModel`, which implements the entity; the repository returns the datasource's `TaskEither` as-is (covariant).
- `mapping`: the datasources return `<R>ResponseModel`; the repository imports the response model (for its extension) and appends `.map((model) => model.toEntity())`.
- `domain`: no response model; the datasource base and the Retrofit / dio_graphql datasource return `TaskEither<Failure, <R>Entity>` and import the entity, which Retrofit parses through its `fromJson`.
