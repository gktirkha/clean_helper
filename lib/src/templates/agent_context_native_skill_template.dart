import '../functions/agent_context/agent_context_info.dart';

/// Name of the skill that keeps `.agents/native_changes.md` in sync.
const nativeSkillName = 'sync-native-changes';

/// When agents should use [nativeSkillName]; the `description` of both
/// `SKILL.md` files.
const nativeSkillDescription =
    'Syncs .agents/native_changes.md with the manual changes in the Flutter '
    'platform folders (android/, ios/, macos/, windows/, linux/, web/): '
    'permissions, Info.plist keys, Podfile and Gradle settings, entitlements '
    'and native code that packages such as permission_handler need, not '
    'what tools change on their own. Use after any manual native change or '
    'after adding a package with platform setup steps, to rebuild the log, '
    'or to delete and recreate a platform folder.';

/// `.agents/skills/sync-native-changes/SKILL.md`, in the open Agent Skills
/// format (`name` and `description` front matter), so any agent that reads
/// skills from `.agents/skills/` finds it.
String agentContextNativeSkillTemplate(AgentContextInfo info) {
  final monorepo = info.apps.isNotEmpty;
  final folders = monorepo
      ? 'Each app has its own platform folders:\n'
            '${info.apps.map((a) => '`$a/`').join(', ')}.\n'
            'Work app by app, running the commands below in the app\'s '
            'folder,\nand keep each app\'s entries apart in the log.'
      : 'The platform folders are at the project root.';
  return '''
---
name: $nativeSkillName
description: "$nativeSkillDescription"
---

# Sync native changes

`.agents/native_changes.md` lists the manual changes in the platform
folders: edits made by hand and setup commands run on purpose, so a
platform can be recreated from `flutter create` plus that file. Changes
that tools make on their own are left out, because recreating the folder
redoes them. This skill makes the file match the folders. It changes only
the log, never native code, unless the user asks.

## 1. Find the platform folders

$folders
Use only the `android/`, `ios/`, `macos/`, `windows/`, `linux/` and `web/`
folders that exist.

## 2. Find what differs from `flutter create`

Make a fresh project to compare against, in a temporary folder outside the
project:

```bash
flutter create --org <org> --project-name <name> --platforms <platforms> <tmp>
```

- `<name>`: `name:` in the app's `pubspec.yaml`.
- `<org>`: the Android `applicationId` (in `android/app/build.gradle` or
  `build.gradle.kts`) without its last segment. If it does not match the
  iOS `PRODUCT_BUNDLE_IDENTIFIER`, the ids were changed: record them.
- Use the project's Flutter (`fvm flutter` when `.fvmrc` exists) and write
  its version in the log, since `flutter create` templates change between
  versions.

Then compare each platform folder with the fresh one:

```bash
git diff --no-index --stat <tmp>/android android
git diff --no-index <tmp>/android android
```

The diff shows manual and automatic changes together. Record only the
manual ones, and skip what tools do on their own:

- Build output and generated files: `build/`, `.gradle/`, `.dart_tool/`,
  `ephemeral/`, `xcuserdata/`, `*.iml`, `local.properties`,
  `Flutter/Generated.xcconfig`, `flutter_export_environment.sh`,
  `GeneratedPluginRegistrant.*`, `generated_plugin_registrant.*`,
  `generated_plugins.cmake`.
- CocoaPods' own work from `pod install`: `Pods/`, `.symlinks/`,
  `Podfile.lock`, the `.xcworkspace`, and its `project.pbxproj` entries
  (`Pods_Runner.framework`, `[CP]` build phases, `Pods-Runner.*.xcconfig`
  includes).
- Flutter's migrations: settings `flutter run` or `flutter build` update
  in Gradle, `Podfile` or Xcode files ("Upgrading …" in their output). Run
  the fresh `flutter create` with the project's Flutter version to keep
  these out of the diff.
- Lock files and `key.properties` (written by `tools/write_key_properties.dart`
  from config).

What is left is manual: entries someone added, values someone changed,
files someone added. Read `project.pbxproj` for meaning (build settings,
capabilities, added files and targets), not for every id. Generated
launcher icons and splash screens count as manual, since someone ran the
tool on purpose: they are one entry, the command
(`dart run flutter_launcher_icons`), not the image files.

`git log -p --follow -- <file>` shows when and why a change was made. When
you can't tell whether a change was manual, ask the user rather than
guessing.

## 3. Find why each change exists

Usually a dependency in `pubspec.yaml` whose README has Android or iOS
setup steps: `permission_handler`, `image_picker`, `firebase_*`,
`google_maps_flutter`, `url_launcher`, `flutter_local_notifications`,
`geolocator` and the like. Otherwise it is the app's own native code
(method channels, Kotlin / Swift classes) or a build need (`minSdk`,
signing, flavors, entitlements).

Also check the other way: for each dependency with platform setup steps,
check that its steps are done. Report missing ones; do not add them
unasked.

## 4. Update the log

In `.agents/native_changes.md`:

- One entry per manual change, under its platform${monorepo ? ' and app' : ''}, in
  the format the file's comment shows: the files, why, and the exact
  snippet to add and where.
- Add missing entries, fix wrong ones and delete entries whose change is
  gone. Keep the existing "why" unless it is wrong.
- Fill in the Project section: org, ids, platforms, Flutter version.
- Whole files you add (`google-services.json`, `.entitlements`, Kotlin /
  Swift classes, `xcconfig` files): list the path and how to get it back
  (the command that makes it, or "copy it back").
- Never write secrets: keystore passwords, API keys, or the content of
  `google-services.json` and `GoogleService-Info.plist`. Write where they
  come from.

## 5. Report

Tell the user what you added, changed and removed, and which packages'
setup steps look missing.

## Recreating a platform

1. Run steps 1 to 4 first, so the log is complete.
2. Move the folder aside instead of deleting it: `mv ios ios.bak`.
3. `flutter create --org <org> --project-name <name> --platforms ios .`
   with the values from the log's Project section.
4. Apply every entry for that platform, and copy back or regenerate the
   files it lists.
5. `flutter pub get`, then `pod install` in `ios/` or `macos/`, and rerun
   the tools the log names (`flutterfire configure`,
   `dart run flutter_launcher_icons`).
6. Build (`flutter build apk --debug`, `flutter build ios --no-codesign`)
   and run step 2 again: only what the log lists should differ. Then
   delete the backup.
''';
}
