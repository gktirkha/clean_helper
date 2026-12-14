/// The open-source licenses package's `OssPackageDetails`: one package's
/// links, authors, dependency graph and license text.
String ossPackageDetailsTemplate() => r'''
import 'package:material_ui/material_ui.dart';

import '../models/oss_license_catalog.dart';
import '../models/oss_package.dart';
import '../oss_licenses_strings.dart';
import 'oss_widgets.dart';

/// Everything known about one package: description, tags, links, authors,
/// its place in the dependency graph and the full license text.
class OssPackageDetails extends StatelessWidget {
  const OssPackageDetails({
    super.key,
    required this.package,
    required this.catalog,
    required this.strings,
    required this.onSelectPackage,
    this.onOpenLink,
    this.padding = const .fromLTRB(20, 8, 20, 32),
  });

  final OssPackage package;
  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;

  /// Called when a dependency or dependent chip is tapped.
  final ValueChanged<OssPackage> onSelectPackage;
  final ValueChanged<Uri>? onOpenLink;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = package;
    final links = [
      if (p.homepageUri case final uri?)
        (Icons.public_rounded, strings.homepage, uri),
      if (p.repositoryUri case final uri? when uri != p.homepageUri)
        (Icons.code_rounded, strings.repository, uri),
      if (p.pubDevUri case final uri?)
        (Icons.inventory_2_outlined, strings.pubDev, uri),
    ];
    final usedBy = catalog.usedBy(p.name);

    return ListView(
      key: PageStorageKey('oss-details-${p.name}'),
      padding: padding,
      children: [
        SelectableText(p.name, style: theme.textTheme.headlineSmall),
        if (p.version case final version?)
          Padding(
            padding: const .only(top: 4),
            child: Text(
              strings.versionLabel(version),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            ),
          ),
        if (p.description.trim().isNotEmpty)
          Padding(
            padding: const .only(top: 12),
            child: SelectableText(
              p.description.trim(),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        const SizedBox(height: 16),
        OssPackageTags(package: p, catalog: catalog, strings: strings),
        if (links.isNotEmpty) ...[
          OssSectionHeader(strings.links),
          for (final (icon, label, uri) in links)
            OssLinkTile(
              icon: icon,
              label: label,
              uri: uri,
              strings: strings,
              onOpenLink: onOpenLink,
            ),
        ],
        if (p.authors.isNotEmpty) ...[
          OssSectionHeader(strings.authors, count: p.authors.length),
          for (final author in p.authors)
            Padding(
              padding: const .symmetric(vertical: 4),
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  Expanded(child: SelectableText(author)),
                ],
              ),
            ),
        ],
        _DependencySection(
          title: strings.dependsOn,
          names: p.dependencies,
          catalog: catalog,
          strings: strings,
          onSelectPackage: onSelectPackage,
        ),
        _DependencySection(
          title: strings.devDependsOn,
          names: p.devDependencies,
          catalog: catalog,
          strings: strings,
          onSelectPackage: onSelectPackage,
        ),
        _DependencySection(
          title: strings.usedBy,
          names: usedBy,
          catalog: catalog,
          strings: strings,
          onSelectPackage: onSelectPackage,
        ),
        _LicenseText(package: p, strings: strings),
      ],
    );
  }
}

class _DependencySection extends StatelessWidget {
  const _DependencySection({
    required this.title,
    required this.names,
    required this.catalog,
    required this.strings,
    required this.onSelectPackage,
  });

  final String title;
  final List<String> names;
  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;
  final ValueChanged<OssPackage> onSelectPackage;

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: .start,
      children: [
        OssSectionHeader(title, count: names.length),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in names)
              if (catalog[name] case final dep?)
                ActionChip(
                  label: Text(name),
                  avatar: catalog.shipsInApp(name)
                      ? const Icon(Icons.phone_android_rounded, size: 16)
                      : const Icon(Icons.construction_rounded, size: 16),
                  onPressed: () => onSelectPackage(dep),
                )
              else
                Tooltip(
                  message: strings.notListed,
                  child: Chip(label: Text(name)),
                ),
          ],
        ),
      ],
    );
  }
}

class _LicenseText extends StatelessWidget {
  const _LicenseText({required this.package, required this.strings});

  final OssPackage package;
  final OssLicensesStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = package.license?.trim();
    final hasText = text != null && text.isNotEmpty;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        OssSectionHeader(
          strings.license,
          trailing: hasText
              ? IconButton(
                  tooltip: strings.copy,
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () => copyToClipboard(context, text, strings),
                )
              : null,
        ),
        if (hasText)
          Padding(
            padding: const .only(bottom: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final id in OssLicenseCatalog.licensesOf(package))
                  OssTag(label: id, color: licenseColor(context, id)),
                OssTag(
                  label: strings.licenseLineCount(
                    '\n'.allMatches(text).length + 1,
                  ),
                ),
                if (package.isMarkdown) OssTag(label: strings.markdown),
              ],
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const .all(16),
            child: SelectableText(
              hasText ? text : strings.noLicenseText,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: hasText ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
''';
