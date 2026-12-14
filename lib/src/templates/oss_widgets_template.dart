/// The open-source licenses package's shared widgets: `OssTag`,
/// `OssPackageTags`, `OssSectionHeader`, `OssLinkTile`, `licenseColor`.
String ossWidgetsTemplate() => r'''
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/oss_license_catalog.dart';
import '../models/oss_package.dart';
import '../oss_licenses_strings.dart';

/// Stable color per license id, from the host theme's palette.
Color licenseColor(BuildContext context, String id) {
  final scheme = Theme.of(context).colorScheme;
  if (id == OssLicenseCatalog.unknownLicense) return scheme.outline;
  final palette = [
    scheme.primary,
    scheme.tertiary,
    scheme.secondary,
    scheme.error,
    scheme.inversePrimary,
    scheme.onSurfaceVariant,
  ];
  return palette[id.codeUnits.fold(0, (a, b) => a + b) % palette.length];
}

/// Copies [text] and confirms with a snackbar.
Future<void> copyToClipboard(
  BuildContext context,
  String text,
  OssLicensesStrings strings,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(strings.copied)));
}

/// Small rounded label.
class OssTag extends StatelessWidget {
  const OssTag({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.tooltip,
  });

  final String label;
  final Color? color;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = color ?? theme.colorScheme.onSurfaceVariant;
    final tag = Container(
      padding: const .symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: .min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 12, color: base),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: base,
              fontWeight: .w600,
            ),
          ),
        ],
      ),
    );
    return tooltip == null ? tag : Tooltip(message: tooltip, child: tag);
  }
}

/// License, dependency kind, shipped / build-only and SDK tags.
class OssPackageTags extends StatelessWidget {
  const OssPackageTags({
    super.key,
    required this.package,
    required this.catalog,
    required this.strings,
  });

  final OssPackage package;
  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kind = catalog.kindOf(package.name);
    final ships = catalog.shipsInApp(package.name);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final id in OssLicenseCatalog.licensesOf(package))
          OssTag(
            label: id,
            color: licenseColor(context, id),
            icon: Icons.gavel_rounded,
          ),
        OssTag(
          label: strings.kind(kind),
          color: kind == .transitive ? null : scheme.primary,
          icon: switch (kind) {
            .direct => Icons.link_rounded,
            .dev => Icons.build_rounded,
            .transitive => Icons.account_tree_outlined,
          },
        ),
        OssTag(
          label: ships ? strings.shipsInApp : strings.buildOnly,
          color: ships ? scheme.tertiary : null,
          icon: ships
              ? Icons.phone_android_rounded
              : Icons.construction_rounded,
        ),
        if (package.isSdk)
          OssTag(label: strings.sdk, icon: Icons.inventory_2_outlined),
      ],
    );
  }
}

/// Section title with an optional count.
class OssSectionHeader extends StatelessWidget {
  const OssSectionHeader(this.title, {super.key, this.count, this.trailing});

  final String title;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const .only(top: 24, bottom: 8),
      child: Row(
        spacing: 8,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (count != null)
            Text(
              '$count',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

/// A link with open and copy actions.
class OssLinkTile extends StatelessWidget {
  const OssLinkTile({
    super.key,
    required this.icon,
    required this.label,
    required this.uri,
    required this.strings,
    this.onOpenLink,
  });

  final IconData icon;
  final String label;
  final Uri uri;
  final OssLicensesStrings strings;

  /// When null, tapping copies the link instead.
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final open = onOpenLink;
    return ListTile(
      contentPadding: .zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(uri.toString(), maxLines: 1, overflow: .ellipsis),
      onTap: open != null
          ? () => open(uri)
          : () => copyToClipboard(context, uri.toString(), strings),
      trailing: Row(
        mainAxisSize: .min,
        children: [
          IconButton(
            tooltip: strings.copy,
            icon: const Icon(Icons.copy_rounded),
            onPressed: () => copyToClipboard(context, uri.toString(), strings),
          ),
          if (open != null)
            IconButton(
              tooltip: strings.openLink,
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () => open(uri),
            ),
        ],
      ),
    );
  }
}
''';
