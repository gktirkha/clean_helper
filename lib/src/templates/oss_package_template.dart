/// The open-source licenses package's `OssPackage`, a freezed model of one
/// package from `dart_pubspec_licenses`.
String ossPackageTemplate() => r'''
import 'package:freezed_annotation/freezed_annotation.dart';

part 'oss_package.freezed.dart';

@freezed
sealed class OssPackage with _$OssPackage {
  const factory OssPackage({
    required String name,
    @Default('') String description,
    @Default(<String>[]) List<String> authors,
    @Default(false) bool isMarkdown,
    @Default(false) bool isSdk,
    @Default(<String>[]) List<String> dependencies,
    @Default(<String>[]) List<String> devDependencies,
    @Default(<String>[]) List<String> spdxIdentifiers,
    String? homepage,
    String? repository,
    String? version,
    String? license,
  }) = _OssPackage;

  const OssPackage._();

  Uri? get pubDevUri => isSdk ? null : .https('pub.dev', '/packages/$name');
  Uri? get homepageUri => _parse(homepage);
  Uri? get repositoryUri => _parse(repository);

  static Uri? _parse(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final uri = Uri.tryParse(url.trim());
    return uri != null && uri.hasScheme ? uri : null;
  }
}
''';
