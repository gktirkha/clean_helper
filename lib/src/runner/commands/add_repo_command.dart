import 'package:args/command_runner.dart';

import '../../commands/add_repo.dart';

class AddRepoCommand extends Command<void> {
  AddRepoCommand() {
    argParser.addFlag(
      'rest',
      negatable: false,
      help:
          'Generate a REST (Retrofit) datasource, whatever '
          'clean-helper.default_data_source says.',
    );
    argParser.addFlag(
      'gql',
      negatable: false,
      help:
          'Generate a GraphQL (dio_graphql) datasource, whatever '
          'clean-helper.default_data_source says. Needs '
          'clean-helper.foundation.network.graphql.',
    );
    argParser.addFlag(
      'no-data-source',
      negatable: false,
      help: 'Skip generating the datasource implementation (and API paths).',
    );
    argParser.addFlag(
      'add-sample',
      negatable: false,
      help:
          'Generate sample get/post methods and request/response model files.',
    );
  }

  @override
  String get name => 'add-repo';

  @override
  String get description =>
      'Generate a repository interface (domain) and implementation (data).';

  @override
  String get invocation =>
      '${runner?.executableName} $name <feature> <repo-name> '
      '[--rest|--gql|--no-data-source] [--add-sample]';

  @override
  void run() => addRepo(
    argResults!.rest,
    noDataSource: argResults!['no-data-source'] as bool,
    rest: argResults!['rest'] as bool,
    gql: argResults!['gql'] as bool,
    addSample: argResults!['add-sample'] as bool,
  );
}
