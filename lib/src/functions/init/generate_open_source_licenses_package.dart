import 'dart:io';

import '../../templates/oss_lib_export_template.dart';
import '../../templates/oss_license_catalog_template.dart';
import '../../templates/oss_licenses_page_template.dart';
import '../../templates/oss_licenses_strings_template.dart';
import '../../templates/oss_package_details_template.dart';
import '../../templates/oss_package_template.dart';
import '../../templates/oss_pubspec_tail_template.dart';
import '../../templates/oss_readme_template.dart';
import '../../templates/oss_test_template.dart';
import '../../templates/oss_widgets_template.dart';
import '../shared/package_barrel_path.dart';
import '../shared/package_barrel_prefix.dart';
import '../shared/package_configs.dart';
import '../shared/write_file.dart';
import 'patch_package_pubspec.dart';
import 'scaffold_package.dart';

/// Creates the open-source licenses package in `<parentDir>/<name>`: the
/// `OssLicenseCatalog` / `OssPackage` models, `OssLicensesStrings` and the
/// `OssLicensesPage` screen for license data from `dart_pubspec_licenses`,
/// plus its tests. Depends on Flutter only; build_runner generates the
/// freezed files.
void generateOpenSourceLicensesPackage(
  PackageConfig package, {
  required String parentDir,
}) {
  final dir = '$parentDir/${package.name}';
  stdout.writeln('📦 Creating ${package.name} package...');

  scaffoldPackage(package, parentDir: parentDir);
  patchPackagePubspec(dir, ossPubspecTailTemplate());

  overwriteFile(
    packageBarrelPath(package, parentDir),
    ossLibExportTemplate(packageBarrelPrefix(package)),
  );
  overwriteFile(
    '$dir/lib/src/models/oss_license_catalog.dart',
    ossLicenseCatalogTemplate(),
  );
  overwriteFile('$dir/lib/src/models/oss_package.dart', ossPackageTemplate());
  overwriteFile(
    '$dir/lib/src/oss_licenses_strings.dart',
    ossLicensesStringsTemplate(),
  );
  overwriteFile(
    '$dir/lib/src/ui/oss_licenses_page.dart',
    ossLicensesPageTemplate(),
  );
  overwriteFile(
    '$dir/lib/src/ui/oss_package_details.dart',
    ossPackageDetailsTemplate(),
  );
  overwriteFile('$dir/lib/src/ui/oss_widgets.dart', ossWidgetsTemplate());
  overwriteFile(
    '$dir/test/${package.name}_test.dart',
    ossTestTemplate(package.import),
  );
  overwriteFile(
    '$dir/README.md',
    ossReadmeTemplate(package.name, package.import),
  );

  stdout.writeln('📦 ${package.name} package created');
  stdout.writeln();
}
