/// The open-source licenses package's `OssLicenseCatalog`: the app plus its
/// dependency graph, with what ships, reverse dependencies and the license mix.
String ossLicenseCatalogTemplate() => r'''
import 'dart:collection';

import 'oss_package.dart';

/// How a package reaches the app.
enum OssDependencyKind {
  /// Listed under the app's `dependencies`.
  direct,

  /// Listed under the app's `dev_dependencies`.
  dev,

  /// Pulled in by another package.
  transitive,
}

/// The app plus every package in its dependency graph, with derived facts:
/// what actually ships in the app, who depends on what, and the license mix.
class OssLicenseCatalog {
  OssLicenseCatalog({
    required this.app,
    required List<OssPackage> packages,
    Set<String>? directDependencies,
    Set<String>? devDependencies,
  }) : packages = .unmodifiable(
         [...packages]..sort((a, b) => a.name.compareTo(b.name)),
       ),
       directDependencies = directDependencies ?? app.dependencies.toSet(),
       devDependencies = devDependencies ?? app.devDependencies.toSet() {
    _byName = {for (final p in this.packages) p.name: p};
    _runtime = _closure(this.directDependencies);
    _usedBy = _reverseDependencies();
    _licenseCounts = _countLicenses();
  }

  /// Unknown or missing SPDX identifier.
  static const String unknownLicense = 'Unknown';

  /// The app the licenses belong to.
  final OssPackage app;

  /// Every package, sorted by name.
  final List<OssPackage> packages;
  final Set<String> directDependencies;
  final Set<String> devDependencies;

  late final Map<String, OssPackage> _byName;
  late final Set<String> _runtime;
  late final Map<String, List<String>> _usedBy;
  late final Map<String, int> _licenseCounts;

  OssPackage? operator [](String name) => _byName[name];

  OssDependencyKind kindOf(String name) => directDependencies.contains(name)
      ? .direct
      : devDependencies.contains(name)
      ? .dev
      : .transitive;

  /// Reachable from the app's `dependencies` (not only dev tooling), so it
  /// is compiled into the shipped app.
  bool shipsInApp(String name) => _runtime.contains(name);

  /// Packages that ship in the app.
  int get shippedCount =>
      packages.where((p) => _runtime.contains(p.name)).length;

  /// Packages in this catalog that list [name] as a dependency.
  List<String> usedBy(String name) => _usedBy[name] ?? const [];

  /// SPDX identifier → number of packages, most common first.
  Map<String, int> get licenseCounts => _licenseCounts;

  /// SPDX identifiers for [package], or [unknownLicense].
  static List<String> licensesOf(OssPackage package) =>
      package.spdxIdentifiers.isEmpty
      ? const [unknownLicense]
      : package.spdxIdentifiers;

  Set<String> _closure(Iterable<String> roots) {
    final seen = <String>{};
    final queue = Queue.of(roots);
    while (queue.isNotEmpty) {
      final name = queue.removeFirst();
      if (!seen.add(name)) continue;
      queue.addAll(_byName[name]?.dependencies ?? const []);
    }
    return seen;
  }

  Map<String, List<String>> _reverseDependencies() {
    final result = <String, List<String>>{};
    for (final p in packages) {
      for (final dep in p.dependencies) {
        (result[dep] ??= []).add(p.name);
      }
    }
    return {for (final e in result.entries) e.key: e.value..sort()};
  }

  Map<String, int> _countLicenses() {
    final counts = <String, int>{};
    for (final p in packages) {
      for (final id in licensesOf(p)) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return .unmodifiable(.fromEntries(sorted));
  }
}
''';
