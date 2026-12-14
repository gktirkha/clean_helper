import 'dart:io';

import '../functions/shared/data_source_type.dart';
import '../functions/shared/entity_type.dart';
import '../functions/shared/abort.dart';
import '../functions/shared/load_package_configs.dart';
import '../functions/shared/package_configs.dart';
import '../functions/shared/read_mono_repo_apps.dart';
import '../functions/shared/resolve_packages_dir.dart';
import '../functions/shared/resolve_slang_settings.dart';

// Does NOT call ensurePubspec() — that would trigger project selection before
// we can print the list. Pubspec presence is checked directly instead.
void listMonoRepoApps() {
  if (!File('pubspec.yaml').existsSync()) {
    abort('pubspec.yaml not found. Run this tool from the project root.');
  }

  loadPackageConfigs();
  final apps = readMonoRepoApps();

  if (apps == null) {
    stdout.writeln('No mono-repo apps configured.');
    stdout.writeln(
      'Add a clean-helper section to pubspec.yaml to declare your apps:',
    );
    stdout.writeln();
    stdout.writeln('  clean-helper:');
    stdout.writeln('    mono_repo_apps:');
    stdout.writeln('      - apps/app1');
    stdout.writeln('      - apps/app2');
  } else {
    stdout.writeln('Detected mono-repo apps (${apps.length}):');
    for (var i = 0; i < apps.length; i++) {
      final label = apps[i].split('/').last;
      stdout.writeln('  ${i + 1}. $label  (${apps[i]})');
    }
  }

  String describe(String key, PackageConfig? p, String fallback) {
    final notCreated = (packageCreateConfig[key] ?? true)
        ? ''
        : '  — not created';
    return p == null
        ? '$fallback$notCreated'
        : '${p.name}  (${p.import})$notCreated';
  }

  stdout.writeln();
  stdout.writeln('Foundation packages (clean-helper.foundation):');
  stdout.writeln(
    '  dir:           ${resolvePackagesDir()}${packagesDirConfig == null ? ' (default)' : ''}',
  );
  stdout.writeln(
    '  utils:         ${describe('utils', utilsPackageConfig, '<app>_utils (default)')}',
  );
  stdout.writeln(
    '    module_name:       ${utilsModuleNameConfig ?? '<UtilsPascal>Module (default)'}',
  );
  stdout.writeln(
    '  localization:  ${describe('localization', localizationPackageConfig, '<app>_localization (default)')}',
  );
  for (final e in resolveSlangSettings().entries) {
    final source = slangSettingsConfig.containsKey(e.key) ? '' : ' (default)';
    stdout.writeln('    ${e.key}: ${e.value}$source');
  }
  stdout.writeln(
    '  router:        ${describe('router', routerPackageConfig, '<app>_router (default)')}',
  );
  stdout.writeln(
    '  theme:         ${describe('theme', themePackageConfig, '<app>_theme (default)')}',
  );
  stdout.writeln(
    '  open_source_licenses: ${describe('open_source_licenses', openSourceLicensesPackageConfig, 'open_source_licenses (default)')}',
  );
  stdout.writeln(
    '  network:       ${describe('network', networkPackageConfig, '<app>_network (default)')}',
  );
  stdout.writeln(
    '    module_name:       ${networkModuleNameConfig ?? '<NetworkPascal>Module (default)'}',
  );
  stdout.writeln(
    '    call_adapter_name: ${callAdapterNameConfig ?? 'AppCallAdapter (default)'}',
  );
  stdout.writeln('    auth_interceptor:  $networkAuthInterceptorConfig');
  stdout.writeln(
    '    graphql:           $networkGraphqlConfig'
    '${networkGraphqlConfig ? '' : ' (default)'}',
  );
  stdout.writeln(
    '    graphql_call_adapter_name: '
    '${graphqlCallAdapterNameConfig ?? 'AppGraphqlCallAdapter (default)'}',
  );

  stdout.writeln(
    '  entity_type: ${resolveEntityType().name}'
    '${entityTypeConfig == null ? ' (default)' : ''}',
  );
  stdout.writeln(
    '  default_data_source: ${resolveDataSource().name}'
    '${defaultDataSourceConfig == null ? ' (default)' : ''}',
  );
  stdout.writeln(
    '  overwrite_analysis_options: $overwriteAnalysisOptionsConfig'
    '${overwriteAnalysisOptionsConfig ? ' (default)' : ''}',
  );
  stdout.writeln(
    '  use_root_analysis: $useRootAnalysisConfig'
    '${useRootAnalysisConfig ? ' (default — monorepo apps include the root file)' : ' (packages include the nearest project)'}',
  );
}
