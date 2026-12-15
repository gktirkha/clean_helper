import 'dart:io';

/// Whether the pubspec in [dir] lists [package] under `dev_dependencies`,
/// with any constraint or source.
bool hasDevDependency(String package, {String dir = '.'}) {
  final pubspec = File('$dir/pubspec.yaml');
  if (!pubspec.existsSync()) return false;

  var inDevDependencies = false;
  for (final line in pubspec.readAsLinesSync()) {
    if (RegExp(r'^[^\s#]').hasMatch(line)) {
      inDevDependencies = RegExp(r'^dev_dependencies\s*:').hasMatch(line);
    } else if (inDevDependencies &&
        RegExp('^\\s+${RegExp.escape(package)}\\s*:').hasMatch(line)) {
      return true;
    }
  }
  return false;
}
