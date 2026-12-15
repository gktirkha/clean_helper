import 'abort.dart';
import 'fvm_exec.dart';
import 'missing_clean_helper_dirs.dart';
import 'package_configs.dart';
import 'tool_version.dart';

/// Aborts, with the commands that fix it, when clean_helper isn't a dev
/// dependency of the project (and, in a monorepo app, of the workspace root).
/// Changes nothing, so call it before anything is written.
void requireCleanHelperDependency() {
  final missing = missingCleanHelperDirs();
  if (missing.isEmpty) return;

  final app = monoRepoAppPath;
  final add =
      '${fvmExec('flutter').join(' ')} pub add '
      "'dev:clean_helper:^$toolVersion'";
  // Shown relative to the folder the command was started from.
  final steps = [
    for (final dir in missing)
      dir == '.' && app != null ? '  (cd $app && $add)' : '  $add',
  ];
  abort(
    'clean_helper must be a dev dependency of '
    '${app == null ? 'this project' : 'the workspace root and $app'}. '
    'Nothing was changed.\n'
    'Add it, then run the command again:\n'
    '\n'
    '${steps.join('\n')}',
  );
}
