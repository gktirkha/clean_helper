import '../functions/shared/sort_imports.dart';

/// The open-source licenses package's widget and catalog tests. [import] is
/// the package's barrel import.
String ossTestTemplate(String import) =>
    '''
${sortImports(["import 'package:flutter_test/flutter_test.dart';", "import 'package:material_ui/material_ui.dart';", "import '$import';"])}
'''
    r'''

OssLicenseCatalog _catalog() => OssLicenseCatalog(
  app: const OssPackage(
    name: 'my_app',
    version: '1.0.0',
    dependencies: ['http', 'bloc'],
    devDependencies: ['build_runner'],
  ),
  packages: const [
    OssPackage(
      name: 'http',
      version: '1.2.0',
      description: 'Composable HTTP requests.',
      dependencies: ['async'],
      spdxIdentifiers: ['BSD-3-Clause'],
      license: 'Copyright (c) Dart\nAll rights reserved.',
      repository: 'https://github.com/dart-lang/http',
    ),
    OssPackage(name: 'bloc', spdxIdentifiers: ['MIT'], license: 'MIT'),
    OssPackage(name: 'async', spdxIdentifiers: ['BSD-3-Clause']),
    OssPackage(
      name: 'build_runner',
      dependencies: ['async', 'watcher'],
      spdxIdentifiers: ['BSD-3-Clause'],
    ),
    OssPackage(name: 'watcher'),
  ],
);

Finder _tile(String text) => find.text(text, findRichText: true);

void main() {
  group('OssLicenseCatalog', () {
    final catalog = _catalog();

    test('sorts packages and classifies kinds', () {
      expect(catalog.packages.map((p) => p.name), [
        'async',
        'bloc',
        'build_runner',
        'http',
        'watcher',
      ]);
      expect(catalog.kindOf('http'), OssDependencyKind.direct);
      expect(catalog.kindOf('build_runner'), OssDependencyKind.dev);
      expect(catalog.kindOf('async'), OssDependencyKind.transitive);
    });

    test('ships only what runtime dependencies reach', () {
      expect(catalog.shipsInApp('async'), isTrue);
      expect(catalog.shipsInApp('build_runner'), isFalse);
      expect(catalog.shipsInApp('watcher'), isFalse);
      expect(catalog.shippedCount, 3);
    });

    test('reverse dependencies and license counts', () {
      expect(catalog.usedBy('async'), ['build_runner', 'http']);
      expect(catalog.licenseCounts, {
        'BSD-3-Clause': 3,
        'MIT': 1,
        OssLicenseCatalog.unknownLicense: 1,
      });
    });
  });

  Widget app(Size size) => MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(home: OssLicensesPage(catalog: _catalog())),
  );

  testWidgets('defaults to shipped packages; search and scope filter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const Size(400, 1600)));

    expect(_tile('http  v1.2.0'), findsOneWidget);
    expect(_tile('watcher'), findsNothing);

    await tester.tap(find.text('All · 5'));
    await tester.pump();
    expect(_tile('watcher'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'composable');
    await tester.pump();
    expect(_tile('http  v1.2.0'), findsOneWidget);
    expect(_tile('bloc'), findsNothing);
  });

  testWidgets('phone layout opens details with license text', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const Size(400, 1600)));

    await tester.tap(_tile('http  v1.2.0'));
    await tester.pumpAndSettle();
    expect(find.text('Repository'), findsOneWidget);
    expect(
      find.text('Copyright (c) Dart\nAll rights reserved.'),
      findsOneWidget,
    );
    expect(find.text('2 lines'), findsOneWidget);
  });

  testWidgets('wide layout shows details beside the list', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const Size(1200, 900)));

    expect(find.textContaining('Select a package'), findsOneWidget);
    await tester.tap(_tile('bloc'));
    await tester.pump();
    expect(
      find.text('Select a package to see its details and license.'),
      findsNothing,
    );
    expect(find.text('Used by'), findsNothing);
    expect(find.text('License'), findsOneWidget);
  });

  testWidgets('appName overrides the package name; summary can be hidden', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: OssLicensesPage(catalog: _catalog(), appName: 'My Shop'),
      ),
    );
    expect(find.text('My Shop'), findsOneWidget);
    expect(find.text('my_app'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: OssLicensesPage(catalog: _catalog(), showSummary: false),
      ),
    );
    expect(find.text('my_app'), findsNothing);
    expect(find.text('Licenses'), findsNothing);
    expect(_tile('http  v1.2.0'), findsOneWidget);
  });
}
''';
