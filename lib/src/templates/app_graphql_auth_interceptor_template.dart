/// `lib/core/network/interceptors/app_graphql_auth_interceptor.dart`: the
/// app's token logic for the network package's `GraphqlAuthInterceptor`.
String appGraphqlAuthInterceptorTemplate(String networkImport) =>
    '''
import '$networkImport';

class AppGraphqlAuthInterceptor extends GraphqlAuthInterceptor {
  AppGraphqlAuthInterceptor({required super.noAuthDio});

  @override
  Future<String?> getAccessToken() async {
    // TODO: Read access token from storage (the same as AppAuthInterceptor)
    return null;
  }

  @override
  Future<String?> refreshAccessToken() async {
    // TODO: Refresh and persist tokens, return the new access token
    // (share the refresh with AppAuthInterceptor if both APIs use one token)
    return null;
  }

  @override
  Future<void> onRefreshFailed(Object? error, StackTrace? stackTrace) async {
    // TODO: Clear stored tokens & handle logout
  }
}
''';
