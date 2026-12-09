import 'abort.dart';
import 'package_configs.dart';

/// The datasource `add-repo` generates (`clean-helper.default_data_source`,
/// overridden by `--rest` / `--gql`).
enum DataSourceType {
  /// Retrofit: `rest_<repo>_data_source.dart` on the default `Dio`. The
  /// default.
  rest,

  /// dio_graphql: `gql_<repo>_data_source.dart` on the GraphQL `Dio`
  /// (`foundation.network.graphql`).
  gql,
}

/// `--rest` / `--gql` when given, else [defaultDataSourceConfig] (default
/// `rest`). Aborts on both flags or an unknown config value.
DataSourceType resolveDataSource({bool rest = false, bool gql = false}) {
  if (rest && gql) abort('Pass only one of --rest and --gql.');
  if (rest) return DataSourceType.rest;
  if (gql) return DataSourceType.gql;

  final value = defaultDataSourceConfig?.toLowerCase();
  if (value == null) return DataSourceType.rest;
  for (final type in DataSourceType.values) {
    if (type.name == value) return type;
  }
  abort(
    'Unknown clean-helper.default_data_source "$defaultDataSourceConfig". '
    'Use ${DataSourceType.values.map((t) => t.name).join(' or ')}.',
  );
}
