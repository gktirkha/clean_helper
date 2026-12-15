import 'dart:io';

import 'abort.dart';
import 'check_version_mismatch.dart';
import 'load_package_configs.dart';
import 'package_configs.dart';
import 'require_clean_helper_dependency.dart';
import 'resolve_mono_repo_project.dart';
import 'sync_app_tool_version.dart';

/// First call of every command that works on an app: loads the config, picks
/// the monorepo app, requires clean_helper as a dev dependency and checks the
/// version stamp.
///
/// Setup commands that add the dependency themselves
/// (`addCleanHelperDependency`) pass [requireDependency] `false`.
void ensurePubspec({bool requireDependency = true}) {
  if (!File('pubspec.yaml').existsSync()) {
    abort(
      'pubspec.yaml not found. Run this tool from the Flutter project root.',
    );
  }
  if (!packageConfigsLoaded) loadPackageConfigs();
  resolveMonoRepoProject();
  // Before syncAppToolVersion, which writes to the app's pubspec.
  if (requireDependency) requireCleanHelperDependency();
  syncAppToolVersion();
  checkVersionMismatch();
}
