import '../functions/shared/sort_imports.dart';

/// `lib/core/network/failures/graphql_failure.dart`: the [Failure] the app's
/// GraphQL call adapter returns for GraphQL errors.
String graphqlFailureTemplate(String utilsImport) =>
    '''
${sortImports(["import 'package:dio_graphql/dio_graphql.dart';", "import '$utilsImport';"])}

/// A [Failure] from a GraphQL response's `errors`.
class GraphqlFailure extends Failure {
  GraphqlFailure({super.message, this.statusCode, this.errors = const []});

  /// HTTP status code of the response, if any.
  final int? statusCode;

  /// The response's GraphQL errors.
  final List<GraphQLError> errors;

  /// The first error's `extensions.code`, such as `UNAUTHENTICATED`.
  String? get code => errors.firstOrNull?.code;
}
''';
