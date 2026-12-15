import 'dart:io';

import 'fvm_exec.dart';
import 'missing_clean_helper_dirs.dart';
import 'run_command.dart';
import 'tool_version.dart';

/// Adds clean_helper, at the running version, to the dev dependencies of the
/// project (and, in a monorepo app, of the workspace root) where it's
/// missing. For setup commands; the others call
/// `requireCleanHelperDependency`.
void addCleanHelperDependency() {
  for (final dir in missingCleanHelperDirs()) {
    runCommand([
      ...fvmExec('flutter'),
      'pub',
      'add',
      'dev:clean_helper:^$toolVersion',
    ], workingDirectory: dir);
    stdout.writeln(
      '  📦 clean_helper ^$toolVersion added to dev_dependencies'
      '${dir == '.' ? '' : ' of the workspace root'}',
    );
  }
}
