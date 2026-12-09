/// The network package's abstract `GraphqlAuthInterceptor`, a dio_graphql
/// `GqlInterceptor`. Apps extend it (see `appGraphqlAuthInterceptorTemplate`)
/// and register the subclass in DI.
String graphqlAuthInterceptorTemplate() => r'''
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dio_graphql/dio_graphql.dart';
import 'package:flutter/foundation.dart';

/// Base GraphQL auth interceptor: attaches the access token to every
/// operation and, when a result says the token expired (HTTP 401 or an
/// `UNAUTHENTICATED` error code by default), refreshes it once (concurrent
/// failures share the same refresh) and retries the operation once.
///
/// Host apps provide the token logic by extending this class and registering
/// it in DI as [GraphqlAuthInterceptor]:
///
/// ```dart
/// @lazySingleton
/// GraphqlAuthInterceptor graphqlAuthInterceptor(
///   @Named(GraphqlDIKeys.noAuthDio) Dio noAuthDio,
/// ) => AppGraphqlAuthInterceptor(noAuthDio: noAuthDio);
/// ```
abstract class GraphqlAuthInterceptor extends GqlInterceptor {
  GraphqlAuthInterceptor({required this.noAuthDio});

  /// GraphQL [Dio] without this interceptor; retries go through it.
  @protected
  final Dio noAuthDio;

  Future<String?>? _refreshFuture;

  /// Current access token, or `null` if the user is not authenticated.
  @protected
  FutureOr<String?> getAccessToken();

  /// Refreshes and persists tokens, returning the new access token, or
  /// `null` if refresh is not possible. Throwing is treated like `null`.
  @protected
  Future<String?> refreshAccessToken();

  /// Called when refresh fails or returns `null` (e.g. clear tokens, logout).
  @protected
  FutureOr<void> onRefreshFailed(Object? error, StackTrace? stackTrace) {}

  /// Whether [result] should trigger a token refresh. Defaults to HTTP 401
  /// or a GraphQL error with code `UNAUTHENTICATED`.
  @protected
  bool shouldRefresh(GqlResult result) =>
      result.statusCode == 401 ||
      result.hasErrorCode(const ['UNAUTHENTICATED']);

  /// Header name the token is sent in.
  @protected
  String get authHeaderKey => 'Authorization';

  /// Formats the token as the header value.
  @protected
  String formatAuthHeader(String token) => 'Bearer $token';

  @override
  Future<void> onOperation(
    RequestOptions options,
    GqlOperation operation,
  ) async {
    final token = await getAccessToken();
    if (token != null) options.headers[authHeaderKey] = formatAuthHeader(token);
  }

  @override
  Future<Response<dynamic>?> onResult(GqlResult result) async {
    if (!shouldRefresh(result) || result.operation.retries > 0) return null;

    final newToken = await _refreshOnce();
    if (newToken == null) return null;

    result.options.headers[authHeaderKey] = formatAuthHeader(newToken);
    return retry(noAuthDio, result.options);
  }

  Future<String?> _refreshOnce() =>
      _refreshFuture ??= _refresh().whenComplete(() => _refreshFuture = null);

  Future<String?> _refresh() async {
    try {
      final token = await refreshAccessToken();
      if (token == null) await onRefreshFailed(null, null);
      return token;
    } catch (e, s) {
      await onRefreshFailed(e, s);
      return null;
    }
  }
}
''';
