/// The open-source licenses package's `OssLicensesPage`: searchable,
/// filterable list, side by side with details on wide screens.
String ossLicensesPageTemplate() => r'''
import 'package:material_ui/material_ui.dart';

import '../models/oss_license_catalog.dart';
import '../models/oss_package.dart';
import '../oss_licenses_strings.dart';
import 'oss_package_details.dart';
import 'oss_widgets.dart';

/// Which packages the list shows.
enum OssScope {
  all,

  /// Compiled into the shipped app.
  shipped,
  direct,
  dev,
}

/// Searchable, filterable license screen. Shows list and details side by
/// side on wide screens; on phones details open as their own page.
class OssLicensesPage extends StatefulWidget {
  const OssLicensesPage({
    super.key,
    required this.catalog,
    this.strings = const OssLicensesStrings(),
    this.onOpenLink,
    this.appIcon,
    this.appName,
    this.showSummary = true,
    this.initialScope = .shipped,
  });

  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;

  /// Opens homepage / repository / pub.dev links. When null, links are
  /// copied to the clipboard instead, so the package needs no url_launcher.
  final ValueChanged<Uri>? onOpenLink;

  /// Shown in the summary card, e.g. the app's logo.
  final Widget? appIcon;

  /// Display name for the summary card. Defaults to the package name from
  /// pubspec (e.g. `consumer`), which users rarely recognise.
  final String? appName;

  /// Show the summary card (app name, package counts, license mix). The
  /// list, search and filters are shown either way.
  final bool showSummary;

  /// Shipped-in-app by default: what users actually run.
  final OssScope initialScope;

  /// Width from which list and details are shown side by side.
  static const double splitBreakpoint = 840;

  @override
  State<OssLicensesPage> createState() => _OssLicensesPageState();
}

class _OssLicensesPageState extends State<OssLicensesPage> {
  final _search = TextEditingController();
  late OssScope _scope = widget.initialScope;
  String? _license;
  OssPackage? _selected;

  OssLicenseCatalog get _catalog => widget.catalog;
  OssLicensesStrings get _strings => widget.strings;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _inScope(OssPackage p, OssScope scope) => switch (scope) {
    .all => true,
    .shipped => _catalog.shipsInApp(p.name),
    .direct => _catalog.kindOf(p.name) == .direct,
    .dev => _catalog.kindOf(p.name) == .dev,
  };

  int _count(OssScope scope) =>
      _catalog.packages.where((p) => _inScope(p, scope)).length;

  List<OssPackage> get _visible {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final p in _catalog.packages)
        if (_inScope(p, _scope) &&
            (_license == null ||
                OssLicenseCatalog.licensesOf(p).contains(_license)) &&
            (query.isEmpty || _matches(p, query)))
          p,
    ];
  }

  static bool _matches(OssPackage p, String query) =>
      p.name.toLowerCase().contains(query) ||
      p.description.toLowerCase().contains(query) ||
      (p.version?.toLowerCase().contains(query) ?? false) ||
      p.authors.any((a) => a.toLowerCase().contains(query)) ||
      OssLicenseCatalog.licensesOf(p)
          .any((id) => id.toLowerCase().contains(query));

  void _clearFilters() => setState(() {
    _search.clear();
    _license = null;
    _scope = .all;
  });

  void _open(OssPackage package, {required bool split}) {
    if (split) {
      setState(() => _selected = package);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _DetailsPage(
          package: package,
          catalog: _catalog,
          strings: _strings,
          onOpenLink: widget.onOpenLink,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.title)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final split = constraints.maxWidth >= OssLicensesPage.splitBreakpoint;
          final list = _buildList(context, split: split);
          if (!split) return list;
          final selected = _selected;
          return Row(
            crossAxisAlignment: .stretch,
            children: [
              Flexible(flex: 2, child: list),
              const VerticalDivider(width: 1),
              Flexible(
                flex: 3,
                child: selected == null
                    ? _Placeholder(text: _strings.selectPackage)
                    : OssPackageDetails(
                        key: ValueKey(selected.name),
                        package: selected,
                        catalog: _catalog,
                        strings: _strings,
                        onOpenLink: widget.onOpenLink,
                        onSelectPackage: (p) => _open(p, split: true),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, {required bool split}) {
    final visible = _visible;
    final scheme = Theme.of(context).colorScheme;
    final filtered =
        _search.text.isNotEmpty || _license != null || _scope != .all;

    return CustomScrollView(
      slivers: [
        if (widget.showSummary)
          SliverPadding(
            padding: const .fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: _SummaryCard(
                catalog: _catalog,
                strings: _strings,
                appIcon: widget.appIcon,
                appName: widget.appName,
                selectedLicense: _license,
                onLicenseSelected: (id) =>
                    setState(() => _license = _license == id ? null : id),
              ),
            ),
          ),
        PinnedHeaderSliver(
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Padding(
              padding: const .fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: [
                  SearchBar(
                    controller: _search,
                    hintText: _strings.searchHint,
                    leading: const Icon(Icons.search_rounded),
                    elevation: const WidgetStatePropertyAll(0),
                    trailing: [
                      if (_search.text.isNotEmpty)
                        IconButton(
                          tooltip: _strings.clearFilters,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: _search.clear,
                        ),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: .horizontal,
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final scope in OssScope.values)
                          ChoiceChip(
                            label: Text(
                              '${_scopeLabel(scope)} · ${_count(scope)}',
                            ),
                            selected: _scope == scope,
                            onSelected: (_) => setState(() => _scope = scope),
                          ),
                        if (_license case final id?)
                          InputChip(
                            label: Text(id),
                            avatar: Icon(
                              Icons.gavel_rounded,
                              size: 16,
                              color: licenseColor(context, id),
                            ),
                            onDeleted: () => setState(() => _license = null),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    _strings.packageCount(visible.length),
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _Placeholder(
              text: _strings.noResults,
              action: filtered
                  ? TextButton(
                      onPressed: _clearFilters,
                      child: Text(_strings.clearFilters),
                    )
                  : null,
            ),
          )
        else
          SliverPadding(
            padding: const .only(bottom: 24),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, i) => _PackageTile(
                package: visible[i],
                catalog: _catalog,
                strings: _strings,
                selected: split && _selected == visible[i],
                onTap: () => _open(visible[i], split: split),
              ),
            ),
          ),
      ],
    );
  }

  String _scopeLabel(OssScope scope) => switch (scope) {
    .all => _strings.scopeAll,
    .shipped => _strings.scopeShipped,
    .direct => _strings.scopeDirect,
    .dev => _strings.scopeDev,
  };
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.catalog,
    required this.strings,
    required this.selectedLicense,
    required this.onLicenseSelected,
    this.appIcon,
    this.appName,
  });

  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;
  final String? selectedLicense;
  final ValueChanged<String> onLicenseSelected;
  final Widget? appIcon;
  final String? appName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = catalog.app;
    final counts = catalog.licenseCounts;
    final total = counts.values.fold(0, (a, b) => a + b);

    return Card.outlined(
      margin: .zero,
      // Explicit so a host cardTheme shape can't drop the outline.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              spacing: 12,
              children: [
                ?appIcon,
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 4,
                    children: [
                      Text(
                        appName ?? app.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (app.version case final v?)
                        Text(
                          strings.versionLabel(v),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _Stat(value: catalog.packages.length, label: strings.scopeAll),
                _Stat(value: catalog.shippedCount, label: strings.scopeShipped),
                _Stat(
                  value: catalog.directDependencies.length,
                  label: strings.scopeDirect,
                ),
                _Stat(
                  value: catalog.devDependencies.length,
                  label: strings.scopeDev,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(strings.licenseMix, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            // Proportional bar of license usage.
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    for (final MapEntry(:key, :value) in counts.entries)
                      Expanded(
                        flex: value,
                        child: ColoredBox(color: licenseColor(context, key)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in counts.entries)
                  FilterChip(
                    avatar: CircleAvatar(
                      backgroundColor: licenseColor(context, key),
                      radius: 5,
                    ),
                    label: Text(
                      '$key · $value · '
                      '${(value / total * 100).toStringAsFixed(0)}%',
                    ),
                    selected: selectedLicense == key,
                    showCheckmark: false,
                    onSelected: (_) => onLicenseSelected(key),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text('$value', style: theme.textTheme.headlineSmall),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.package,
    required this.catalog,
    required this.strings,
    required this.selected,
    required this.onTap,
  });

  final OssPackage package;
  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final description = package.description.trim();

    return Material(
      color: selected ? scheme.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const .symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 4,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: package.name,
                            style: theme.textTheme.titleSmall,
                          ),
                          if (package.version case final v?)
                            TextSpan(
                              text: '  ${strings.versionLabel(v)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFamily: 'monospace',
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (description.isNotEmpty)
                      Text(
                        description,
                        maxLines: 2,
                        overflow: .ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 2),
                    OssPackageTags(
                      package: package,
                      catalog: catalog,
                      strings: strings,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const .all(32),
        child: Column(
          mainAxisSize: .min,
          spacing: 12,
          children: [
            Icon(
              Icons.description_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            Text(
              text,
              textAlign: .center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Phone-sized details page; dependency chips push further pages.
class _DetailsPage extends StatelessWidget {
  const _DetailsPage({
    required this.package,
    required this.catalog,
    required this.strings,
    this.onOpenLink,
  });

  final OssPackage package;
  final OssLicenseCatalog catalog;
  final OssLicensesStrings strings;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(package.name)),
      body: OssPackageDetails(
        package: package,
        catalog: catalog,
        strings: strings,
        onOpenLink: onOpenLink,
        onSelectPackage: (p) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _DetailsPage(
              package: p,
              catalog: catalog,
              strings: strings,
              onOpenLink: onOpenLink,
            ),
          ),
        ),
      ),
    );
  }
}
''';
