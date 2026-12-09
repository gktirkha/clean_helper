/// `lib/core/network/constants/api_paths.dart`; [graphql] adds `graphqlUrl`,
/// the GraphQL endpoint (see [graphqlUrlConstant]).
String coreApiPathsTemplate({bool graphql = false}) =>
    '''
sealed class ApiPaths {
  static const String baseUrl = 'https://your-api.com/api/';${graphql ? '\n$graphqlUrlConstant' : ''}
}
''';

/// The `ApiPaths.graphqlUrl` line, also added to an existing `ApiPaths` when
/// GraphQL is turned on later.
const graphqlUrlConstant =
    "  static const String graphqlUrl = 'https://your-api.com/graphql';";
