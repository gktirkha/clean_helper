import 'dart:io';

import '../functions/entity/generate_entity_file.dart';
import '../functions/init/run_build_runner.dart';
import '../functions/init/run_dart_format.dart';
import '../functions/repo/generate_api_paths.dart';
import '../functions/repo/generate_data_repo.dart';
import '../functions/repo/generate_data_source_base.dart';
import '../functions/repo/generate_domain_repo.dart';
import '../functions/repo/generate_gql_data_source.dart';
import '../functions/repo/generate_request_model.dart';
import '../functions/repo/generate_response_model.dart';
import '../functions/repo/generate_rest_data_source.dart';
import '../functions/repo/generate_use_cases.dart';
import '../functions/shared/abort.dart';
import '../functions/shared/data_source_type.dart';
import '../functions/shared/ensure_pubspec.dart';
import '../functions/shared/entity_type.dart';
import '../functions/shared/resolve_call_adapter_name.dart';
import '../functions/shared/resolve_graphql_call_adapter_name.dart';
import '../functions/shared/resolve_network_package.dart';
import '../functions/shared/resolve_utils_package.dart';

/// Generates the domain and data layers of a repository. The datasource is
/// REST (Retrofit) or GraphQL (dio_graphql): `--rest` / `--gql`, else
/// `clean-helper.default_data_source`; `--no-data-source` skips it.
void addRepo(
  List<String> args, {
  bool runBuildRunnerAfter = true,
  bool noDataSource = false,
  bool rest = false,
  bool gql = false,
  bool addSample = false,
}) {
  ensurePubspec();

  if (args.length < 2) {
    abort(
      'Usage: clean-helper add-repo <feature> <repo_name> '
      '[--rest|--gql|--no-data-source] [--add-sample]\n'
      '   Example: clean-helper add-repo home invoice',
    );
  }

  final feature = args[0].toLowerCase();
  final repoName = args[1].toLowerCase();
  final utilsImport = resolveUtilsPackage().import;
  final dataSource = resolveDataSource(rest: rest, gql: gql);

  final dataDir = 'lib/features/$feature/data';
  final domainDir = 'lib/features/$feature/domain/repositories';
  final entitiesDir = 'lib/features/$feature/domain/entities';

  // add-network-module wires the app to the network package (and, with
  // foundation.network.graphql, to its GraphQL Dio).
  final setUpFile = switch (dataSource) {
    DataSourceType.rest => 'lib/core/network/di/network_config_module.dart',
    DataSourceType.gql => 'lib/core/network/di/graphql_config_module.dart',
  };
  final isSetUp = File(setUpFile).existsSync();
  final generateRest =
      !noDataSource && isSetUp && dataSource == DataSourceType.rest;
  final generateGql =
      !noDataSource && isSetUp && dataSource == DataSourceType.gql;

  stdout.writeln('🚀 Generating data layer: feature=$feature, repo=$repoName');

  final type = resolveEntityType();
  generateEntityFile(entitiesDir, repoName, type);
  generateDomainRepo(domainDir, repoName, utilsImport, addSample: addSample);
  generateDataSourceBase(
    dataDir,
    repoName,
    utilsImport,
    type,
    addSample: addSample,
  );

  if (addSample) {
    generateUseCases(feature, repoName, utilsImport);
    generateRequestModel(dataDir, repoName);
    if (type != EntityType.domain) {
      generateResponseModel(dataDir, repoName, type);
    }
  } else {
    stdout.writeln(
      '  ⏭  Skipping request/response models (--add-sample not set).',
    );
  }

  generateDataRepo(dataDir, repoName, utilsImport, type, addSample: addSample);

  if (generateRest) {
    generateApiPaths(dataDir, feature, repoName);
    generateRestDataSource(
      dataDir,
      feature,
      repoName,
      utilsImport,
      type,
      callAdapter: resolveCallAdapterName(),
      addSample: addSample,
    );
  } else if (generateGql) {
    generateGqlDataSource(
      dataDir,
      repoName,
      utilsImport,
      resolveNetworkPackage().import,
      type,
      callAdapter: resolveGraphqlCallAdapterName(),
      addSample: addSample,
    );
  } else if (noDataSource) {
    stdout.writeln('  ⏭  Skipping the datasource (--no-data-source).');
  } else if (dataSource == DataSourceType.rest) {
    stdout.writeln(
      '  ⚠️  Network layer not set up (no $setUpFile; run add-network-module) '
      '— skipping REST datasource and API paths.',
    );
  } else {
    stdout.writeln(
      '  ⚠️  GraphQL not set up (no $setUpFile; set '
      'clean-helper.foundation.network.graphql: true and run '
      'add-network-module) — skipping the GraphQL datasource.',
    );
  }

  runDartFormat();
  if (runBuildRunnerAfter) runBuildRunner();

  stdout.writeln();
  stdout.writeln(
    '✅ Data layer for "$repoName" generated in feature "$feature".',
  );
  stdout.writeln();
  stdout.writeln('Next steps:');
  final steps = [
    'Add method signatures to $dataDir/datasources/${repoName}_data_source_base.dart',
    if (generateRest) ...[
      'Add your endpoint paths to $dataDir/constants/${feature}_api_paths.dart',
      'Add @GET/@POST methods to $dataDir/datasources/rest_${repoName}_data_source.dart',
    ],
    if (generateGql)
      'Add @Query/@Mutation methods to $dataDir/datasources/gql_${repoName}_data_source.dart',
    if (addSample)
      'Add fields to the request/response models.'
    else if (generateRest || generateGql)
      'Add the request/response models your methods use.',
    'Implement repository methods in $dataDir/repositories/${repoName}_repository_impl.dart',
  ];
  for (var i = 0; i < steps.length; i++) {
    stdout.writeln('  ${i + 1}. ${steps[i]}');
  }
}
