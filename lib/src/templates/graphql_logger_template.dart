/// The network package's dio_graphql `ParseErrorLogger`. Logs through
/// `dart:developer` under [packageName], like `RetrofitLogger`.
String graphqlLoggerTemplate(String packageName) =>
    '''
import 'dart:developer' as developer;

import 'package:dio_graphql/dio_graphql.dart';

class GraphqlLogger implements ParseErrorLogger {
  @override
  void logError(Object error, StackTrace stackTrace, GqlParseContext context) {
    developer.log(
      'Error while parsing \${context.operationName ?? context.operationType}'
      '.\${context.field} with data \${context.json ?? "N/A"}',
      name: '$packageName',
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
''';
