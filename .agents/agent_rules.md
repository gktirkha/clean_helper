# Rules for AI Agents

Hard constraints for changing clean_helper. `conventions.md` explains the reasoning; `extending.md` has step-by-step recipes.

---

## File structure

- **One public function per file** under `lib/src/`, named after the file (`sort_imports.dart` → `sortImports`). The exceptions:
  - `shared/write_file.dart` defines both `writeFile` and `overwriteFile`.
  - Shared state files (`scope_option.dart`, `package_configs.dart`, `tool_version.dart`) hold variables or typedefs rather than a function.
  - A template file may also hold a constant tied to its template: `gitignoreMarker`, `vscodeRecommendedExtensions`.
- **Command files** (`lib/src/commands/`) contain exactly one function, the command entry point. Put helpers in `lib/src/functions/<group>/`.
- **New helpers get a new file.** Never add a second function to an existing file.
- **Templates** live in `lib/src/templates/`, one `…Template` function per file, returning `String`. Generator functions never contain inline template strings.
- `lib/clean_helper.dart` exports command files only — never functions or templates.
- `bin/clean_helper.dart` is the only entry point and only runs `CleanHelperRunner`. Commands are registered in the runner, not added to `bin/`.

## Writing files in the target project

- Use `writeFile(path, content)` for files the user may edit. It skips files that already exist.
- Use `overwriteFile(path, content)` only for tool-owned files, such as `<app>_router_module.dart` or package scaffolding. Write `analysis_options.yaml` files through `writeAnalysisOptions()`, which follows `overwrite_analysis_options`.
- Never call `File(...).writeAsStringSync` directly.
- Both helpers create parent directories, so never create directories before writing. `Directory.createSync` is allowed only in `init/create_directories.dart`, for empty folders `init` scaffolds, and in `init/scaffold_package.dart`, because `flutter create` fails inside a workspace when the package's parent folder doesn't exist.
- A command with an overwrite flag picks its writer once: `final write = overwrite ? overwriteFile : writeFile`.

## Paths and imports

- Every path is a plain relative string, relative to the **target project's** current directory. Don't use `path.join` or absolute paths.
- Inside clean_helper, import shared helpers as `../shared/<file>.dart` and templates as `../../templates/<file>.dart`. Templates may import from `../functions/shared/` (`camelCase`, `sortImports`, …). No circular imports.
- **Generated code** uses relative imports for files inside the app, and `package:` imports for other packages. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Generated imports must satisfy `directives_ordering`. Build any import list containing a runtime value — a configured package or a user-derived name — with `sortImports([...])`, one call per section (`dart:`, then `package:`, then relative). A configured import may be either a package URI or a relative path, so check `startsWith('package:')` and put it in the matching section.

## Naming in generated code

- Feature and repo names arrive in snake_case. Use `pascalCase(x)` for classes, `camelCase(x)` for **every** identifier (fields, parameters, constants), and `kebabCase(x)` for URL paths. Never put a raw snake_case name in an identifier.

## Commands and monorepos

- **Every command calls `ensurePubspec()` first.** It loads the root-pubspec config, handles monorepo app selection (which changes `Directory.current`), requires clean_helper as a dev dependency and checks the version stamp. The only exceptions are `list-mono-repo-apps`, which must not trigger selection, `add-config`, `add-melos-config`, `add-vscode-extensions`, `add-agent-context` and `create-foundation`, which work on the current (root) directory, and the global `--version` flag, which is handled in the runner.
- **clean_helper must be a dev dependency** of the project and, in a monorepo app, of the workspace root. `ensurePubspec()` enforces it through `requireCleanHelperDependency()`, which aborts before anything is written. Setup commands (`init`, `create-foundation`, `add-config`, `add-melos-config`) call `addCleanHelperDependency()` instead; `init` passes `ensurePubspec(requireDependency: false)`. `add-agent-context` skips `ensurePubspec()`, so it calls `requireCleanHelperDependency()` itself. `list-mono-repo-apps`, `add-vscode-extensions` and `--version` don't check.
- Never add monorepo detection anywhere except `shared/resolve_mono_repo_project.dart`.
- Anything read from the **root** pubspec must be read in `loadPackageConfigs()` — which `ensurePubspec()` calls before the directory change — and stored in a shared global in `shared/package_configs.dart`. Commands read the global; they never re-read the root pubspec.
- New `clean-helper:` keys are parsed with `readCleanHelperFields(path)`. A missing key means the default behaviour.
- Get workspace package names and imports from `resolveUtilsPackage()`, `resolveLocalizationPackage()`, `resolveRouterPackage()`, `resolveThemePackage()`, `resolveNetworkPackage()` and `resolveOpenSourceLicensesPackage()`. Never build `<app>_utils`, `<app>_localization`, `<app>_theme`, `<app>_network` or `<app>_router` by hand, and never hard-code a package import in a template — take the import as a parameter.
- Get the packages folder from `resolvePackagesDir()` (`foundation.dir`, default `foundation`). Never hard-code `foundation/` or `packages/` paths.
- `loadPackageConfigs()` runs once per process (`packageConfigsLoaded`). Don't call it again after the monorepo `chdir`.
- **Every config key is in the `add-config` template and the README sample.** Whenever you add, rename or remove a `clean-helper:` key, update `templates/clean_helper_config_template.dart` and the README's Sample configuration section in the same change. In both, every key gets a `##` comment above it saying what it does and its default. In the template, keys with a fixed default are active with that value, and app-dependent keys (names, imports, class names) are commented out with a single `#`. Never use inline comments, and keep every comment indented inside the block.

## No backward compatibility

- Templates and commands target only what the current `init` generates. Don't add detection of older layouts, compatibility flags or upgrade paths; note breaking changes in the CHANGELOG instead.

## Toolchain

- Run every `dart`/`flutter` command through `fvmExec('dart')` / `fvmExec('flutter')`.
- Run external processes through `runCommand` (or `runCommandStreamed` when the output is the point). Both abort on a non-zero exit, so later steps never run on a half-finished state. Never swallow a failure with a warning.
- Add dependencies with `flutter pub add`, never `dart pub add`.
- Only command functions call `runDartFormat()` and `runBuildRunner()`, never helpers.

## Versioning and docs

- `toolVersion` in `shared/tool_version.dart` must always equal `version:` in `pubspec.yaml`. Bump both together, and add a CHANGELOG section for the new version.
- Never edit `clean-helper.version` in a target project; only `writeToolVersion()` writes it.
- A behaviour change updates `README.md`, the matching `.agents/commands/<command>.md`, and `structure.md` for new or renamed files.
- After changing the source, `dart analyze` must report no issues and `dart format` must leave nothing to change.
- **Keep the generated AI context current.** When a user-facing command, the generated layout or a rule for generated code changes, update `functions/agent_context/agent_command_docs.dart` and the `agent_context_*` templates in the same change (see `commands/add_agent_context.md`).
