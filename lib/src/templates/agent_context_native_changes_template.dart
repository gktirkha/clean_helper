import '../functions/agent_context/agent_context_info.dart';

/// File name of the native changes log in `.agents/`.
const nativeChangesFileName = 'native_changes.md';

/// `.agents/native_changes.md`: the log of hand-made changes in the platform
/// folders, so a platform can be recreated with `flutter create`.
///
/// Project-owned once written: `add-agent-context` writes it only when it
/// is missing, even with `--overwrite`.
String agentContextNativeChangesTemplate(AgentContextInfo info) {
  final monorepo = info.apps.isNotEmpty;
  final where = monorepo
      ? 'each app\'s platform folders (`android/`, `ios/`, `macos/`,\n'
            '`windows/`, `linux/`, `web/` in each app folder)'
      : 'the platform folders (`android/`, `ios/`, `macos/`,\n'
            '`windows/`, `linux/`, `web/`)';
  final appLine = monorepo ? '\n- App: `${info.apps.first}`' : '';
  final project = monorepo
      ? info.apps
            .map(
              (a) =>
                  '''
### `$a`

- Org:
- Android applicationId:
- iOS / macOS bundle id:
- Platforms:''',
            )
            .join('\n\n')
      : '''
- Org:
- Android applicationId:
- iOS / macOS bundle id:
- Platforms:''';
  return '''
# Native changes

Manual changes in $where:
edits made by hand and setup commands run on purpose, on top of what
`flutter create` makes. With this file, a platform folder can be deleted,
recreated with `flutter create` and brought back to how it is now.

Changes tools make on their own are not listed: `flutter pub get`,
`pod install`, builds, plugin registration, lock files and the migrations
Flutter applies. Recreating the folder redoes them.

Add an entry in the same change as the native edit. To rebuild this file
from the folders, or to recreate a platform, follow the
`sync-native-changes` skill (`.agents/skills/sync-native-changes/SKILL.md`).

Never write secrets here: say where a key or config file comes from
(`flutterfire configure`, `tools/write_key_properties.dart`), not its
content.

## Project

What `flutter create` needs to recreate a platform.

$project
- Flutter version:

## Changes

None yet.

<!-- One entry per change, under a `### <platform>` heading:

#### Camera permission (permission_handler)$appLine
- Files: `android/app/src/main/AndroidManifest.xml`
- Why: `permission_handler` asks for the camera on the scan page.
- Change, inside `<manifest>`:

  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  ```
-->
''';
}
