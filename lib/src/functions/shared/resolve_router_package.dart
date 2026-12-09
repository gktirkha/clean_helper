import 'package_configs.dart';
import 'read_package_name.dart';

/// `clean-helper.foundation.router`, or the default `<app>_router` package
/// (created by `init`): `<App>RouterBase`, `<App>RouterRefresh`. Reads the
/// app name from the current directory.
PackageConfig resolveRouterPackage() {
  final configured = routerPackageConfig;
  if (configured != null) return configured;
  final name = '${readPackageName()}_router';
  return (
    name: name,
    import: 'package:$name/$name.dart',
    create: packageCreateConfig['router'] ?? true,
  );
}
