import 'dart:io';

/// Deletes `flutter create`'s `test/widget_test.dart`, which tests the
/// `MyApp` counter that `init` replaces and would fail to analyze. A file
/// that no longer references `MyApp()` was written by the user and is kept.
void removeDefaultWidgetTest() {
  final file = File('test/widget_test.dart');
  if (!file.existsSync()) return;
  if (!file.readAsStringSync().contains('MyApp()')) {
    stdout.writeln('  ⏭  Kept test/widget_test.dart (not the flutter default)');
    return;
  }
  file.deleteSync();
  stdout.writeln(
    '  🗑  Removed: test/widget_test.dart (flutter create default)',
  );
}
