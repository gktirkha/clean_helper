import 'has_dev_dependency.dart';
import 'package_configs.dart';

/// The folders, relative to the current directory, whose pubspec must list
/// clean_helper as a dev dependency but doesn't: the project and, in a
/// monorepo app, the workspace root (first).
List<String> missingCleanHelperDirs() {
  final app = monoRepoAppPath;
  return [
    if (app != null) List.filled(app.split('/').length, '..').join('/'),
    '.',
  ].where((dir) => !hasDevDependency('clean_helper', dir: dir)).toList();
}
