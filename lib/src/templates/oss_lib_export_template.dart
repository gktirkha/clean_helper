/// The open-source licenses package's barrel. [prefix] leads from the barrel
/// back to `lib/` (see `packageBarrelPrefix`).
String ossLibExportTemplate(String prefix) =>
    '''
/// Open-source license screen for apps that generate their license data
/// with `dart_pubspec_licenses`.
///
/// Map the generated `Package` objects to [OssPackage], build an
/// [OssLicenseCatalog] and show an [OssLicensesPage]. Depends on Flutter
/// only, so it can be reused in any project.
library;

export '${prefix}src/models/oss_license_catalog.dart';
export '${prefix}src/models/oss_package.dart';
export '${prefix}src/oss_licenses_strings.dart';
export '${prefix}src/ui/oss_licenses_page.dart';
export '${prefix}src/ui/oss_package_details.dart';
export '${prefix}src/ui/oss_widgets.dart' show OssPackageTags, OssTag;
''';
