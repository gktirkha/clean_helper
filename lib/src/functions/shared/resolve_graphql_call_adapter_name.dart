import 'package_configs.dart';

/// The app's dio_graphql call adapter class:
/// `foundation.network.graphql_call_adapter_name`, else `AppGraphqlCallAdapter`.
String resolveGraphqlCallAdapterName() =>
    graphqlCallAdapterNameConfig ?? 'AppGraphqlCallAdapter';
