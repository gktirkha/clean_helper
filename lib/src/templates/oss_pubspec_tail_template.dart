/// The open-source licenses package depends only on Flutter, `material_ui`
/// and `freezed_annotation`; its tests use `flutter_test`.
String ossPubspecTailTemplate() => '''
resolution: workspace

dependencies:
  flutter:
    sdk: flutter
  freezed_annotation:
  material_ui:

dev_dependencies:
  build_runner:
  flutter_lints:
  flutter_test:
    sdk: flutter
  freezed:
''';
