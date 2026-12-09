/// The network package depends on nothing in the workspace. [graphql] adds
/// dio_graphql (for `GqlInterceptor` and its `ParseErrorLogger`).
String networkPubspecTailTemplate({bool graphql = false}) =>
    '''
resolution: workspace

dependencies:
  dio:${graphql ? '\n  dio_graphql:' : ''}
  dio_lens:
  flutter:
    sdk: flutter
  freezed_annotation:
  injectable:
  retrofit:

dev_dependencies:
  build_runner:
  flutter_lints:
  freezed:
  injectable_generator:
''';
