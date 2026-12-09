import '../functions/shared/sort_imports.dart';

/// `lib/core/network/adapters/app_graphql_call_adapter.dart`: turns every
/// dio_graphql call into a lazy `TaskEither<Failure, T>`. GraphQL errors
/// become `GraphqlFailure`, HTTP errors `ApiFailure`. [className] comes from
/// `foundation.network.graphql_call_adapter_name`.
String appGraphqlCallAdapterTemplate(String className, String utilsImport) =>
    '''
${sortImports(["import 'package:dio/dio.dart';", "import 'package:dio_graphql/dio_graphql.dart';", "import '$utilsImport';", "import 'package:fpdart/fpdart.dart';"])}

import '../../data/models/error_model.dart';
import '../failures/api_failure.dart';
import '../failures/graphql_failure.dart';

/// Converts every dio_graphql call into a `TaskEither<Failure, T>`: GraphQL
/// errors become [GraphqlFailure], HTTP errors [ApiFailure].
class $className<T> extends CallAdapter<Future<T>, TaskEither<Failure, T>> {
  @override
  TaskEither<Failure, T> adapt(Future<T> Function() call) {
    return TaskEither.tryCatch(call, (e, s) {
      AppLogger.error('GraphQL call failed', error: e, stackTrace: s);
      return _toFailure(e);
    });
  }

  Failure _toFailure(Object e) {
    if (e is Failure) return e;
    if (e is GraphQLException) {
      return GraphqlFailure(
        message: e.errors.firstOrNull?.message,
        statusCode: e.response?.statusCode,
        errors: e.errors,
      );
    }
    if (e is! DioException) return Failure(message: e.toString());

    final error = ErrorModel.tryParse(e.response?.data);
    return ApiFailure(
      message: error?.errors.firstOrNull ?? e.message,
      statusCode: e.response?.statusCode,
      error: error,
    );
  }
}
''';
