import 'dart:io';

import '../functions/agent_context/generate_agent_context.dart';
import '../functions/shared/abort.dart';
import '../functions/shared/load_package_configs.dart';
import '../functions/shared/require_clean_helper_dependency.dart';

// Does NOT call ensurePubspec() — the context describes the whole project, so
// it belongs in the current directory (the workspace root in a monorepo), and
// ensurePubspec() would switch into an app first.

/// Writes `.agents/` (rules, architecture and one file per clean-helper
/// command) plus `AGENTS.md` / `CLAUDE.md` pointers, for AI coding tools.
/// [overwrite] rewrites the generated files that already exist.
void addAgentContext({bool overwrite = false}) {
  if (!File('pubspec.yaml').existsSync()) {
    abort('pubspec.yaml not found. Run this tool from the project root.');
  }
  requireCleanHelperDependency();
  loadPackageConfigs();

  stdout.writeln('🚀 Generating AI context...');
  generateAgentContext(overwrite: overwrite);
  stdout.writeln();
  stdout.writeln('✅ Done.');
}
