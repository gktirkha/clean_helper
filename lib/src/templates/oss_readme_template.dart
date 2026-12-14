/// The open-source licenses package's `README.md`: how an app builds an
/// `OssLicenseCatalog` from melos `generate_license`'s output and opens the
/// page. [name] is the package name, [import] its barrel import.
String ossReadmeTemplate(String name, String import) =>
    '''
# $name

Open-source license screen for apps that generate their license data with
[`dart_pubspec_licenses`](https://pub.dev/packages/dart_pubspec_licenses).
Depends on Flutter only and follows the host app's Material theme.

## Setup

1. Add the package, and `dart_pubspec_licenses` as a dev dependency. The dev
   dependency only marks the app for melos `generate_license`, which runs the
   globally activated generator (bootstrap activates it), so its version
   doesn't matter: the app may stay on one without `spdxIdentifiers`.

   ```bash
   flutter pub add $name dev:dart_pubspec_licenses
   ```

2. Generate the license data into `lib/generated/oss/oss.dart`:

   ```bash
   melos generate_license
   ```

3. Map the generated packages to a catalog, e.g. in
   `lib/core/licenses/oss_catalog.dart`:

   ```dart
   import '$import';

   import '../../generated/oss/oss.dart' as oss;

   /// License data for this app, from `lib/generated/oss/oss.dart`
   /// (`melos generate_license`).
   OssLicenseCatalog buildOssCatalog() => OssLicenseCatalog(
     app: _map(oss.thisPackage),
     packages: oss.allDependencies.map(_map).toList(),
     directDependencies: {for (final p in oss.dependencies) p.name},
     devDependencies: {for (final p in oss.devDependencies) p.name},
   );

   OssPackage _map(oss.Package p) => OssPackage(
     name: p.name,
     description: p.description,
     authors: p.authors,
     isMarkdown: p.isMarkdown,
     isSdk: p.isSdk,
     dependencies: [for (final d in p.dependencies) d.name],
     devDependencies: [for (final d in p.devDependencies) d.name],
     homepage: p.homepage,
     repository: p.repository,
     version: p.version,
     license: p.license,
     spdxIdentifiers: p.spdxIdentifiers,
   );
   ```

## Usage

```dart
Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => OssLicensesPage(
      catalog: buildOssCatalog(),
      appName: 'My App',
      strings: const OssLicensesStrings(title: 'Open-source licenses'),
      onOpenLink: (uri) {}, // e.g. url_launcher; null copies links instead
    ),
  ),
);
```

| Parameter | Default | Effect |
|---|---|---|
| `catalog` | — | The app and its packages |
| `strings` | English | Every label; pass a translated `OssLicensesStrings` |
| `onOpenLink` | null | Opens homepage / repository / pub.dev links; null copies them |
| `appIcon`, `appName` | none / package name | Shown in the summary card |
| `showSummary` | `true` | The summary card with counts and the license mix |
| `initialScope` | `OssScope.shipped` | `all`, `shipped`, `direct` or `dev` |
''';
