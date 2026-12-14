import 'package_configs.dart';

/// `clean-helper.foundation.open_source_licenses`, or the default
/// `open_source_licenses` package (created by `init`). The name doesn't
/// depend on the app: the package is the same in every project.
PackageConfig resolveOpenSourceLicensesPackage() {
  final configured = openSourceLicensesPackageConfig;
  if (configured != null) return configured;
  const name = 'open_source_licenses';
  return (
    name: name,
    import: 'package:$name/$name.dart',
    create: packageCreateConfig['open_source_licenses'] ?? true,
  );
}
