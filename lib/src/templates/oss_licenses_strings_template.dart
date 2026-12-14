/// The open-source licenses package's `OssLicensesStrings`: every label the
/// screens show, English by default.
String ossLicensesStringsTemplate() => r'''
import 'package:freezed_annotation/freezed_annotation.dart';

import 'models/oss_license_catalog.dart';

part 'oss_licenses_strings.freezed.dart';

/// Every label the license screens show. English by default; pass a
/// translated instance to localize.
@freezed
sealed class OssLicensesStrings with _$OssLicensesStrings {
  const factory OssLicensesStrings({
    @Default('Open-source licenses') String title,
    @Default('Search packages, licenses, authors') String searchHint,
    @Default('All') String scopeAll,
    @Default('In app') String scopeShipped,
    @Default('Direct') String scopeDirect,
    @Default('Dev') String scopeDev,
    @Default('Direct') String kindDirect,
    @Default('Dev dependency') String kindDev,
    @Default('Transitive') String kindTransitive,
    @Default('Ships in app') String shipsInApp,
    @Default('Build-time only') String buildOnly,
    @Default('SDK') String sdk,
    @Default('Markdown') String markdown,
    @Default('Licenses') String licenseMix,
    @Default('Clear filters') String clearFilters,
    @Default('No packages match your filters.') String noResults,
    @Default('Select a package to see its details and license.')
    String selectPackage,
    @Default('Links') String links,
    @Default('Homepage') String homepage,
    @Default('Repository') String repository,
    @Default('pub.dev') String pubDev,
    @Default('Authors') String authors,
    @Default('Depends on') String dependsOn,
    @Default('Dev dependencies') String devDependsOn,
    @Default('Used by') String usedBy,
    @Default('License') String license,
    @Default('No license text was found for this package.')
    String noLicenseText,
    @Default('Copy') String copy,
    @Default('Copied to clipboard') String copied,
    @Default('Open link') String openLink,

    /// Shown for a dependency that isn't part of this catalog.
    @Default('Not in this app') String notListed,
    @Default(OssLicensesStrings._packages)
    String Function(int count) packageCount,
    @Default(OssLicensesStrings._lines)
    String Function(int count) licenseLineCount,
    @Default(OssLicensesStrings._version)
    String Function(String version) versionLabel,
  }) = _OssLicensesStrings;

  const OssLicensesStrings._();

  String kind(OssDependencyKind kind) => switch (kind) {
    .direct => kindDirect,
    .dev => kindDev,
    .transitive => kindTransitive,
  };

  static String _packages(int n) => n == 1 ? '1 package' : '$n packages';
  static String _lines(int n) => n == 1 ? '1 line' : '$n lines';
  static String _version(String v) => 'v$v';
}
''';
