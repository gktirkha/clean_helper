# clean_helper

A Dart CLI that scaffolds Flutter apps in **Clean Architecture** and keeps generating code in the same shape as the app grows: features, repositories, entities, routing, dependency injection, BLoC and the network layer.

It works in a single Flutter app and in a pub-workspace monorepo with several apps and shared packages.

---

## Contents

- [Installation](#installation)
- [Quick start](#quick-start)
- [How it works](#how-it-works)
- [Commands](#commands)
  - Project setup: [`init`](#init) · [`bootstrap`](#bootstrap) · [`create-foundation`](#create-foundation) · [`add-network-module`](#add-network-module)
  - Code generation: [`add-feature`](#add-feature) · [`add-repo`](#add-repo) · [`add-entity`](#add-entity) · [`remove-feature`](#remove-feature) · [`regenerate-router`](#regenerate-router)
  - Build steps: [`build-runner`](#build-runner) · [`generate-localizations`](#generate-localizations)
  - Workspace and tooling: [`add-config`](#add-config) · [`add-melos-config`](#add-melos-config) · [`add-vscode-extensions`](#add-vscode-extensions) · [`add-agent-context`](#add-agent-context) · [`generate-tools`](#generate-tools)
  - Inspection: [`list-mono-repo-apps`](#list-mono-repo-apps)
- [Configuration](#configuration)
- [Monorepos](#monorepos)
- [The generated project](#the-generated-project)
- [Using the generated code](#using-the-generated-code)
- [Requirements](#requirements)
- [Sample configuration](#sample-configuration)

---

## Installation

From [pub.dev](https://pub.dev/packages/clean_helper):

```bash
dart pub global activate clean_helper
```

From a local checkout:

```bash
dart pub global activate --source path /path/to/clean_helper
```

A path activation runs a compiled snapshot. After changing the source, run the activate command again so `clean-helper` picks it up.

```bash
clean-helper --version                # check the installed version
clean-helper install-completion-files # shell completion, one-off
```

### Dev dependency

clean_helper must also be a dev dependency of the project it runs in. In a monorepo, that's the workspace root **and** the app:

```bash
flutter pub add 'dev:clean_helper:^5.0.0'
```

- **Setup commands add it for you**, at the running version, where it's missing: [`init`](#init) (the app and, in a monorepo, the root), [`create-foundation`](#create-foundation), [`add-config`](#add-config) and [`add-melos-config`](#add-melos-config) (the current directory).
- **Every other command stops** if it's missing. It prints the commands that add it, changes nothing and exits with code 1.
- `list-mono-repo-apps`, `add-vscode-extensions` and `--version` don't need it.

Any constraint or source (`path:`, `git:`) under `dev_dependencies` counts.

---

## Quick start

### A single app

```bash
flutter create my_app && cd my_app
clean-helper init                                  # scaffold + network package and home DI
clean-helper add-feature orders                    # routes, router, bloc, page
clean-helper add-repo orders order --add-sample    # data + domain layer with sample GET/POST
```

### A monorepo

```bash
cd my_workspace                         # root pubspec.yaml with workspace: and apps under apps/
clean-helper add-config                 # write the clean-helper: block, then edit it
clean-helper create-foundation            # shared utils / localization / router (+ network) packages
clean-helper --scope=consumer init
```

See [Monorepos](#monorepos) for the full setup.

---

## How it works

- **Run it from the project root.** In a monorepo, run it from the workspace root: commands that work on an app switch into it first (see [Monorepos](#monorepos)).
- **Configuration lives in `pubspec.yaml`**, under a `clean-helper:` key. Every key is optional. See [Configuration](#configuration).
- **Shared code lives in workspace packages:** utils, localization, router, theme, open-source licenses and, optionally, network. `init` creates them under `foundation/` and lists them under `workspace:`, unless you point it at packages that already exist.
- **Your files are never overwritten.** Generated files that already exist are skipped. The exceptions are files clean_helper owns, such as the app's router module and `analysis_options.yaml` (see [`overwrite_analysis_options`](#analysis-options)).
- **Generating commands finish the job.** They run `dart format` and `build_runner` when they're done, in the packages first and then the app.
- **fvm is used when installed.** Every `dart` and `flutter` call goes through [fvm](https://fvm.app). `init` and `bootstrap` start with `fvm use`, except in a monorepo app, where the Flutter version is pinned at the root.
- **A failing step stops the run.** If an external command (`flutter create`, `pub`, `build_runner`, slang, `dart format`) fails, clean-helper prints its output and exits with code 1.

---

## Commands

Global options go **before** the command:

| Option | Description |
|---|---|
| `--scope=<app>` | In a monorepo, pick the app by folder name instead of being prompted |
| `--version` | Print the clean-helper version and exit |
| `-h`, `--help` | Show help; `clean-helper <command> --help` shows a command's options |

| Command | Description |
|---|---|
| **Project setup** | |
| [`init`](#init) | Scaffold a new Flutter project, once |
| [`bootstrap`](#bootstrap) | `pub get`, slang and build_runner after a checkout or pull |
| [`create-foundation`](#create-foundation) | Create the configured workspace packages, e.g. at a monorepo root |
| [`add-network-module`](#add-network-module) | Create the network package and wire the app to it |
| **Code generation** | |
| [`add-feature`](#add-feature) | A feature: routes, router, navigation, bloc and page |
| [`add-repo`](#add-repo) | A repository's data and domain layers |
| [`add-entity`](#add-entity) | A domain entity and its freezed model |
| [`remove-feature`](#remove-feature) | Delete a feature and unregister its router |
| [`regenerate-router`](#regenerate-router) | Rebuild the router module from the features on disk |
| **Build steps** | |
| [`build-runner`](#build-runner) | `build_runner build` or `clean` |
| [`generate-localizations`](#generate-localizations) | Run slang in the localization package |
| **Workspace and tooling** | |
| [`add-config`](#add-config) | Add a commented `clean-helper:` block with every config key |
| [`add-melos-config`](#add-melos-config) | Add melos with bootstrap hooks and scripts |
| [`add-vscode-extensions`](#add-vscode-extensions) | Add recommended VS Code extensions |
| [`add-agent-context`](#add-agent-context) | Write `.agents/` and `AGENTS.md` / `CLAUDE.md` for AI coding tools |
| [`generate-tools`](#generate-tools) | Generate `tools/` scripts for cleaning, bootstrapping and Android builds |
| **Inspection** | |
| [`list-mono-repo-apps`](#list-mono-repo-apps) | Show the monorepo apps and how every config key resolves |

---

### `init`

Scaffolds Clean Architecture into a project fresh from `flutter create`. Run it once.

```bash
clean-helper init                # with network package and home DI module
clean-helper init -nd            # without them
clean-helper init -t             # also generate tools/
clean-helper init -a             # also write AI context (.agents/)
```

The network package and the home DI module are generated by default. `tools/` and the AI context are opt-in:

| Option | Short | Effect |
|---|---|---|
| `--skip-network` | `-n` | Skip the network package and wiring ([`add-network-module`](#add-network-module)) |
| `--skip-di` | `-d` | Skip the `home` feature's DI module |
| `--tools` | `-t` | Also generate the `tools/` scripts ([`generate-tools`](#generate-tools)); ignored in a monorepo app |
| `--agent-context` | `-a` | Also write the AI context ([`add-agent-context`](#add-agent-context)); in a monorepo app, at the workspace root |

**What it does**

1. Runs `fvm use` (single apps only), adds clean_helper to the [dev dependencies](#dev-dependency) where it's missing, writes `analysis_options.yaml` and runs `flutter pub get`.
2. Creates the router, localization, utils, theme and open-source licenses packages under `foundation/` and lists them under `workspace:`. Packages with [`create: false`](#workspace-packages) are skipped; if none are created, the pubspec gets no `workspace:` key.
3. Removes `flutter create`'s `test/widget_test.dart`, which tests the replaced `MyApp`, unless you've changed it. Then generates the app skeleton:
   - `main.dart`, `bootstrap.dart`, `InitService` and `MainApp`
   - the go_router setup in `lib/app/router/`
   - get_it and injectable DI
   - flutter_gen setup: `build.yaml` and `assets/colors/colors.xml`
   - a `home` feature
   - `test/helpers/test_di.dart`: `testDi()` resets DI and starts it with `Environment.test`
   - `test/architecture_test.dart`, which checks the rules in the AI context's `rules.md` (feature independence, clean layers, shared modules, package layering, blocs, freezed)
4. Adds the dependencies below and a clean-helper block to `.gitignore` (generated files, `pubspec.lock`, build output, signing config).
5. Creates the network package and wires the app to it, unless `--skip-network`. With `--tools`, writes `tools/` (not in a monorepo app).
6. Points every package's `analysis_options.yaml` at the shared rules.
7. Runs slang in the localization package, then build_runner in the utils, network and open-source licenses packages and then the app, then `dart format`.
8. Sorts the dependencies in every pubspec and stamps `clean-helper.version`. With `--agent-context`, writes the AI context last.

**Dependencies added to the app**

- **Runtime:** `flutter_bloc`, `go_router`, `get_it`, `injectable`, `freezed_annotation`, `fpdart`, `package_info_plus`, `flutter_svg`, `json_annotation`, `logger`, `material_ui`, `flutter_localizations` (SDK)
- **Dev:** `build_runner`, `injectable_generator`, `freezed`, `flutter_gen_runner`, `json_serializable`, `path` (for the architecture test)
- **Workspace packages:** the router, localization, utils and theme packages, without `path:`. Pub resolves them from the workspace. The open-source licenses package isn't added; see [`foundation.open_source_licenses`](#foundationopen_source_licenses).

---

### `bootstrap`

Gets a checkout ready to run, after a clone or a `git pull` that changed dependencies or generated inputs.

```bash
clean-helper bootstrap
```

It runs these steps in order:

1. `fvm use` (if fvm is installed, and not in a monorepo app)
2. `flutter pub get`
3. slang in the localization package
4. `build_runner build` in the utils and network packages
5. `build_runner build` in the app

Package steps run only for packages under the app's `foundation/`. Packages elsewhere in the workspace are left to their owner, for example [melos](#add-melos-config).

---

### `create-foundation`

Creates the workspace packages from your configuration. It's typically run once at a monorepo root, so every app can share the packages.

```bash
clean-helper create-foundation                    # into foundation/
clean-helper create-foundation --dir=shared/libs  # into shared/libs/
```

| Option | Default | Effect |
|---|---|---|
| `--dir=<path>` | `foundation.dir`, else `foundation` | Folder to create the packages in, relative to the current directory |

**What it does**

1. Creates the utils, localization, router, theme and open-source licenses packages described by [`clean-helper.foundation`](#configuration) in `<dir>/<name>`. It also creates the network package when `foundation.network` is configured. `create` is ignored here: every package is created.
2. Writes the full lint rules to `analysis_options.yaml` in the current directory, and points each package's `analysis_options.yaml` at it.
3. Lists the packages under `workspace:` in the current `pubspec.yaml`, adding the key if it's missing. It warns about `workspace:` entries whose folder has no `pubspec.yaml`, since `pub get` fails on them.
4. Adds clean_helper to the current pubspec's [dev dependencies](#dev-dependency) if it's missing, then runs `flutter pub get`, slang in the localization package, build_runner in the utils, open-source licenses and network packages, then sorts the package pubspecs and formats the code.

**Notes**

- It works on the current directory's `pubspec.yaml` and never prompts for an app. Unconfigured packages get default names from that pubspec's `name`: `<name>_utils`, `<name>_localization`, `<name>_router`.
- A package whose folder already has a `pubspec.yaml` isn't regenerated. It still gets steps 2–4, so rerunning finishes a run that stopped part-way.
- Afterwards, set `create: false` for these packages so each app's `init` uses them instead of creating its own.
- Keep each barrel import outside `lib/src/`, for example `package:x/x.dart`. Importing another package's `src/` triggers the `implementation_imports` lint.

---

### `add-network-module`

Sets up networking as a workspace package, configured by [`foundation.network`](#foundationnetwork). `init` runs it for you unless you pass `--skip-network`.

```bash
clean-helper add-network-module
```

**What it does**

1. Creates the network package in `foundation/<app>_network/` and lists it under `workspace:`, unless it has `create: false` or already exists.
2. Wires the app to it:

   | File | Contents |
   |---|---|
   | `lib/core/network/constants/api_paths.dart` | `ApiPaths.baseUrl` |
   | `lib/core/data/models/error_model.dart` | `@freezed` `ErrorModel`: your backend's error body, with `tryParse` to recognise it |
   | `lib/core/network/failures/api_failure.dart` | `ApiFailure extends Failure`, with the status code and parsed `ErrorModel` |
   | `lib/core/network/adapters/app_call_adapter.dart` | `AppCallAdapter` (`call_adapter_name`): turns every Retrofit call into `TaskEither<Failure, T>`, and HTTP errors into `ApiFailure` |
   | `lib/core/network/interceptors/app_auth_interceptor.dart` | `AppAuthInterceptor`, with TODOs for reading, refreshing and clearing tokens (only with `auth_interceptor`) |
   | `lib/core/network/di/test_environment_network_config_module.dart` | `@test` `NetworkConfig` (`http://localhost/`) for DI started with `Environment.test` |
   | `lib/core/network/di/network_config_module.dart` | Registers (for `@dev` / `@prod`) the package's `NetworkConfig` (base URL, `User-Agent` from `PackageInfo`) and `AppAuthInterceptor` |
   | `lib/app/di/di_initializer.dart` | `.new(<Network>PackageModule)` added to `externalPackageModulesAfter` |
   | `lib/app/init_service.dart` | `DioLens.init(...)` after `Bloc.observer` |

3. Adds the package, `dio`, `dio_lens`, `retrofit` and `json_annotation`, plus dev `retrofit_generator` and `json_serializable`.
4. Formats, then runs build_runner in the package and then the app.

App files that already exist are skipped. After it runs, [`add-repo`](#add-repo) generates REST datasources.

**GraphQL** ([`foundation.network.graphql: true`](#graphql)) adds a second, separate client for [dio_graphql](https://pub.dev/packages/dio_graphql):

| File | Contents |
|---|---|
| `lib/core/network/constants/api_paths.dart` | `ApiPaths.graphqlUrl`, the GraphQL endpoint (added to an existing file too) |
| `lib/core/network/di/graphql_config_module.dart` | Registers (for `@dev` / `@prod`) the `@Named(GraphqlDIKeys.config)` `NetworkConfig` for the GraphQL Dio and `AppGraphqlAuthInterceptor` |
| `lib/core/network/di/test_environment_graphql_config_module.dart` | `@test` GraphQL `NetworkConfig` (`http://localhost/graphql`) |
| `lib/core/network/adapters/app_graphql_call_adapter.dart` | `AppGraphqlCallAdapter` (`graphql_call_adapter_name`): turns every dio_graphql call into `TaskEither<Failure, T>`, GraphQL errors into `GraphqlFailure` and HTTP errors into `ApiFailure` |
| `lib/core/network/failures/graphql_failure.dart` | `GraphqlFailure extends Failure`, with the status code, the GraphQL `errors` and the first error's `code` |
| `lib/core/network/interceptors/app_graphql_auth_interceptor.dart` | `AppGraphqlAuthInterceptor`, with token TODOs (only with `auth_interceptor`) |

It also adds `dio_graphql` and dev `dio_graphql_generator`, and the GraphQL files to the network package (see [`foundation.network`](#foundationnetwork)). Turning `graphql` on later and rerunning `add-network-module` adds them to an existing package.

---

### `add-feature`

Adds a feature with routing, a bloc and a page, and registers its router.

```bash
clean-helper add-feature user_profile [--di] [--bloc-name=<name>] [--no-bloc]
```

| Option | Short | Effect |
|---|---|---|
| `--di` | `-d` | Also generate `di/<feature>_module.dart`, an injectable `@module` |
| `--bloc-name=<name>` | | Name the bloc (snake_case) instead of after the feature: `--bloc-name=profile_page` gives `bloc/profile_page/profile_page_bloc.dart` and `ProfilePageBloc` |
| `--no-bloc` | | No bloc: the page provider builds the page directly |

The name must be **snake_case**. It's used as-is for paths, in PascalCase for classes, in camelCase for identifiers and in kebab-case for the route path. For example, `user_profile` gives `UserProfileRoutes.userProfile = '/user-profile'`. A feature can't have the app's name, because both would generate `<AppPascal>Router`.

**Generated files**

```
lib/
├── app/navigation/
│   └── user_profile_navigation_impl.dart        @LazySingleton(as: UserProfileNavigation)
└── features/user_profile/
    ├── di/user_profile_module.dart              only with --di
    ├── presentation/
    │   ├── bloc/user_profile/
    │   │   ├── user_profile_bloc.dart           @injectable
    │   │   ├── user_profile_event.dart          part of the bloc, @freezed
    │   │   └── user_profile_state.dart          part of the bloc, @freezed
    │   ├── page_providers/
    │   │   └── user_profile_page_provider.dart  BlocProvider + navigation from DI
    │   └── pages/
    │       └── user_profile_page.dart           pure UI, takes navigation as a parameter
    └── router/
        ├── user_profile_routes.dart             route path constants
        ├── user_profile_navigation.dart         where the feature navigates to: goBack([BuildContext? context])
        └── user_profile_router.dart             @lazySingleton, implements <RouterPascal>Base
```

**Notes**

- The router is registered in `lib/app/router/<app>_router_module.dart`. That file is tool-owned: `add-feature`, `remove-feature` and `regenerate-router` rewrite it, with features in alphabetical order.
- A feature's navigation interface only lists where that feature can go (`goBack()` to start). `goBack` pops, or goes home when there is nothing to pop.
- The router's `priority` is a band from the router package's `<RouterPascal>Priority`: `gate` (0, auth and onboarding), `shell` (100, home), `feature` (200, the default) and `fallback` (900, catch-alls). Lower runs first. To open another feature, add a method such as `goToCart()` to it and implement it in `lib/app/navigation/`, without importing the other feature.
- Navigation takes an optional context. Without one, it falls back to `ContextUtils.currentContext` from the utils package, and logs an error if that's unavailable.
- The bloc is `@injectable`, so each page gets a new instance, because `BlocProvider` closes the bloc when the page is disposed.

---

### `add-repo`

Adds a repository to a feature: entity, repository interface and implementation, datasource interface and, with a network package, a REST (Retrofit) or GraphQL (dio_graphql) datasource.

```bash
clean-helper add-repo <feature> <repo_name> [--add-sample] [--rest|--gql|--no-data-source]
```

| Option | Effect |
|---|---|
| `--add-sample` | Adds sample `get<Name>` / `post<Name>` methods at every layer, plus request and response models, params and use cases |
| `--rest` | Generates the Retrofit datasource and API paths, whatever [`default_data_source`](#default-data-source) says |
| `--gql` | Generates the dio_graphql datasource, whatever `default_data_source` says; needs [`graphql`](#graphql) |
| `--no-data-source` | Skips the datasource implementation (and API paths) |

Without `--rest` or `--gql`, the datasource is [`default_data_source`](#default-data-source) (`rest` by default). Passing both aborts.

**Generated files** for `clean-helper add-repo orders order --add-sample`

```
lib/features/orders/
├── domain/
│   ├── entities/order_entity.dart
│   ├── repositories/order_repository.dart            abstract interface
│   ├── params/get_order_params.dart                  --add-sample
│   ├── params/post_order_params.dart                 --add-sample
│   ├── use_cases/get_order_use_case.dart             --add-sample
│   └── use_cases/post_order_use_case.dart            --add-sample
└── data/
    ├── constants/orders_api_paths.dart               REST
    ├── datasources/order_data_source_base.dart       abstract interface
    ├── datasources/rest_order_data_source.dart       REST: @RestApi(callAdapter: …), @Injectable
    ├── datasources/gql_order_data_source.dart        GraphQL instead: @GraphQLApi(callAdapter: …), @Injectable
    ├── models/requests/order_request_model.dart      --add-sample
    ├── models/response/order_response_model.dart     --add-sample; see entity_type
    └── repositories/order_repository_impl.dart       @LazySingleton(as: OrderRepository)
```

**Notes**

- Every layer returns fpdart `TaskEither<Failure, T>`. See [Using the generated code](#using-the-generated-code).
- The entity, the response model and the repository's return depend on [`entity_type`](#entity-type). With `domain` there's no response model: the datasources return `OrderEntity`.
- REST files are generated once [`add-network-module`](#add-network-module) has wired the app, meaning `lib/core/network/di/network_config_module.dart` exists. They use the app's call adapter from `lib/core/network/adapters/`.
- GraphQL datasources need `lib/core/network/di/graphql_config_module.dart` (written by `add-network-module` with [`graphql`](#graphql)). `Gql<Name>DataSource` takes the `@Named(GraphqlDIKeys.dio)` Dio and uses `AppGraphqlCallAdapter`. With `--add-sample`, `get<Name>` is a `@Query('<name>')` and `post<Name>` a `@Mutation('<name>')`; dio_graphql builds the selection set from the response model's fields.
- A second repo in the same feature adds its constant to the existing `<feature>_api_paths.dart`. Other existing files are skipped.

---

### `add-entity`

Adds a domain entity and its freezed model, in a feature or in `lib/core/`.

```bash
clean-helper add-entity <feature|core> <entity_name> [folder]
```

```bash
clean-helper add-entity home invoice            # feature scope
clean-helper add-entity home invoice requests   # model in data/models/requests/
clean-helper add-entity core error              # lib/core/
```

It generates `domain/entities/<name>_entity.dart` and `data/models/[<folder>/]<name>_model.dart` (a `@freezed` class with `fromJson`), shaped by [`entity_type`](#entity-type):

- `implements`: the entity is abstract and the model implements it.
- `mapping`: the entity is freezed, and the model has a `toEntity()` extension.
- `domain`: the entity is freezed with `fromJson`, and no model is generated.

---

### `remove-feature`

Deletes a feature.

```bash
clean-helper remove-feature user_profile
```

It removes the feature's router from `<app>_router_module.dart`, deletes `lib/features/<name>/` and `lib/app/navigation/<name>_navigation_impl.dart`, then formats and runs build_runner, so the generated DI config drops the feature.

---

### `regenerate-router`

Rebuilds the router module from the features on disk.

```bash
clean-helper regenerate-router
```

It rewrites `lib/app/router/<app>_router_module.dart` from every `lib/features/<name>/router/<name>_router.dart`, in alphabetical order, then formats. Use it when the module has drifted from the features that exist.

---

### `build-runner`

Runs build_runner in the app.

```bash
clean-helper build-runner          # build (default)
clean-helper build-runner clean
```

Any other action stops with an error.

---

### `generate-localizations`

Runs slang in the localization package (`foundation/<localization>/`), where `slang.yaml` lives.

```bash
clean-helper generate-localizations
```

It stops with an error if the package isn't under the app's `foundation/`. Run slang where the package lives instead, or use [melos](#add-melos-config).

---

### `add-config`

Adds a `clean-helper:` block listing every [configuration](#configuration) key to the current directory's `pubspec.yaml`, the workspace root in a monorepo.

```bash
clean-helper add-config
```

- Each key has a `##` comment above it explaining what it does and its default.
- Keys with a fixed default are active with that value, so adding the block changes nothing.
- Keys whose default depends on the app, such as names, imports and class names, are commented out with a single `#`. Uncomment one by removing that `#`.
- `version` is the running tool's version.
- `mono_repo_apps` lists every `apps/*/` folder that has a `pubspec.yaml`. If there are none, the key is commented out.

The pubspec is left alone if it already has a `clean-helper:` key. It never prompts for an app.

---

### `add-melos-config`

Adds [melos](https://melos.invertase.dev) to the current directory's `pubspec.yaml`, the workspace root in a monorepo.

```bash
clean-helper add-melos-config
```

1. Adds `melos` to `dev_dependencies`, unless it's already there.
2. Appends a top-level `melos:` block, unless one exists:
   - **`bootstrap` hooks.** Before: `melos use_fvm`, then `dart pub global activate` for clean_helper (from pub.dev, pinned to the running version), slang, flutter_gen, dependency_validator and dart_pubspec_licenses. After: `melos localize`, `melos autogen` and `melos generate_license`.
   - **`clean` hook.** After: `git clean -fdX`, then `melos use_fvm`.
   - **Scripts:**
     - `autogen` and `autogen_watch`: build_runner in every package that depends on it
     - `localize`: slang
     - `fluttergen`
     - `dependency_validator`
     - `generate_license`: the global dart_pubspec_licenses → `lib/generated/oss/oss.dart`, ignoring the workspace packages (`melos list` runs with `MELOS_PACKAGES` unset, so a scoped run still sees them all)
     - `update_packages`
     - `use_fvm`
     - `fix_format`: `dart fix --apply`, then `melos format`

`generate_license` only runs in packages that depend on the [open-source licenses package](#foundationopen_source_licenses). It uses the globally activated `dart_pubspec_licenses`, so the app doesn't depend on that: its 3.0.13+ releases (the ones that write `spdxIdentifiers`) depend on `pana`, whose `cli_util` clashes with `flutter_svg` 2.6.0+. The pinned clean_helper version isn't updated later; edit it in the hook when you upgrade.

---

### `add-vscode-extensions`

Adds clean_helper's recommended extensions to `.vscode/extensions.json` in the current directory. That's the folder you open in VS Code: the workspace root in a monorepo.

```bash
clean-helper add-vscode-extensions
```

The recommended extensions:

- Dart and Flutter
- Bloc, Flutter Helper, Dart Data Class Generator and Flutter Freezed Helper
- Pubspec Assist, Remove Comments, XML and YAML
- Code Spell Checker and Error Lens

- If the file is missing, it's created.
- Otherwise only the missing IDs are added, compared case-insensitively. Your entries and other keys, such as `unwantedRecommendations`, are kept.
- A file with comments isn't plain JSON, so it's left alone and the IDs are printed for you to add.

`init` doesn't run this command.

---

### `add-agent-context`

Writes context for AI coding tools (Claude Code, Codex, Cursor, …) to the current directory, the workspace root in a monorepo. `init --agent-context` does the same at the end of `init`.

```bash
clean-helper add-agent-context       # write missing files only
clean-helper add-agent-context -o    # also rewrite the generated files
```

| Option | Short | Effect |
|---|---|---|
| `--overwrite` | `-o` | Rewrite the generated `.agents/` files that already exist. Your own files are never touched or deleted. |

| File | Contents |
|---|---|
| `.agents/README.md` | Entry point: what to read, and the commands |
| `.agents/rules.md` | Hard rules: scaffold with clean-helper, independent features, clean layers, data folders, shared modules, package layering, blocs, freezed, native changes, files never to edit |
| `.agents/architecture.md` | Where code goes, the foundation packages (with your configured names), DI environments and the monorepo layering |
| `.agents/native_changes.md` | The log of manual changes in the platform folders (`android/`, `ios/`, …), such as the manifest permissions and `Info.plist` keys a package needs. Agents add an entry with every manual native change, so a platform folder can be deleted and recreated with `flutter create`. What tools change on their own (`pod install`, plugin registration, Flutter's migrations) isn't listed |
| `.agents/skills/sync-native-changes/SKILL.md` | A skill, in the open Agent Skills format, that rebuilds `native_changes.md` by comparing the platform folders with a fresh `flutter create` and keeping only the manual changes, and walks through recreating a platform |
| `.claude/skills/sync-native-changes/SKILL.md` | Points Claude Code, which reads skills from `.claude/skills/`, at the skill above |
| `.agents/commands/<command>.md` | When and how to run each clean-helper command |
| `AGENTS.md`, `CLAUDE.md` | A pointer to `.agents/` |

- Generated files that already exist are kept, so a rerun doesn't undo your edits. Run with `--overwrite` after upgrading clean-helper or changing the `clean-helper:` config to refresh them. `README.md` is the exception: it's rewritten every run, because it lists your own rule files.
- `native_changes.md` is written once and is then yours: it is never rewritten, even with `--overwrite`.
- Any other `*.md` file in `.agents/` is yours. clean-helper never changes or deletes it.
- `AGENTS.md` and `CLAUDE.md` are created if missing. An existing one gets the pointer line appended, unless it already mentions `.agents/`.
- It never prompts for an app.

---

### `generate-tools`

Generates Dart scripts in `tools/` that work with or without fvm.

```bash
clean-helper generate-tools [--overwrite]
```

| Option | Short | Effect |
|---|---|---|
| `--overwrite` | `-o` | Replace existing files instead of skipping them |

| Script | Does |
|---|---|
| `tools/clean.dart` | `fvm use`, build_runner clean, `flutter clean`, `git clean -fdX`, then removes empty folders |
| `tools/bootstrap.dart [--clean]` | Optionally cleans, then `pub get`, slang in the localization package, build_runner in the workspace packages and then the app |
| `tools/write_key_properties.dart` | Writes `android/key.properties` from the signing config |
| `tools/build_android.dart [aab\|apk\|both] [--no-clean]` | Cleans, writes `key.properties` and builds a release appbundle and/or APK |
| `tools/command_runner.dart` | Shared process and fvm helpers |
| `tools/config/android_build_config.json` | Signing config, git-ignored. `JKS_PATH`, `STORE_PASSWORD`, `KEY_PASSWORD` and `KEY_ALIAS` override it |

Not available in a monorepo app: there, `tools/` isn't generated, and the workspace root runs these jobs (for example through [`add-melos-config`](#add-melos-config)).

---

### `list-mono-repo-apps`

Prints the monorepo apps and how every [configuration](#configuration) key resolves. It's the quickest way to check your pubspec, and it changes nothing.

```bash
clean-helper list-mono-repo-apps
```

```
Detected mono-repo apps (2):
  1. consumer  (apps/consumer)
  2. organizer  (apps/organizer)

Foundation packages (clean-helper.foundation):
  dir:           foundation (default)
  utils:         my_app_utils  (package:my_app_utils/my_app_utils.dart)
    module_name:       <UtilsPascal>Module (default)
  localization:  <app>_localization (default)
    base_locale: en (default)
    fallback_strategy: base_locale (default)
    input_directory: assets/locales (default)
    input_file_pattern: .locale.json (default)
    output_directory: lib/src/generated (default)
    output_file_name: locales.g.dart (default)
    translate_var: locales (default)
  router:        <app>_router (default)
  theme:         <app>_theme (default)
  open_source_licenses: open_source_licenses (default)
  network:       my_app_network  (package:my_app_network/my_app_network.dart)
    module_name:       <NetworkPascal>Module (default)
    call_adapter_name: AppCallAdapter (default)
    auth_interceptor:  true
    graphql:           false (default)
    graphql_call_adapter_name: AppGraphqlCallAdapter (default)
  entity_type: implements (default)
  default_data_source: rest (default)
  overwrite_analysis_options: true (default)
  use_root_analysis: true (default — monorepo apps include the root file)
```

---

## Configuration

Everything lives under a `clean-helper:` key in `pubspec.yaml`, and every key is optional. In a monorepo, the keys are read from the root pubspec, except `version`, which each app's pubspec stamps for itself.

[`add-config`](#add-config) writes a commented block with every key for you. A full example is in [Sample configuration](#sample-configuration) at the end of this README.

| Key | Default | Purpose |
|---|---|---|
| `version` | written by `init` | Each command warns if it differs from the running tool |
| `mono_repo_apps` | — | App paths in a monorepo; see [Monorepos](#monorepos) |
| [`entity_type`](#entity-type) | `implements` | How entities relate to data models: `implements`, `mapping` or `domain` |
| [`default_data_source`](#default-data-source) | `rest` | The datasource `add-repo` generates: `rest` (Retrofit) or `gql` (dio_graphql) |
| [`foundation.dir`](#workspace-packages) | `foundation` | Folder the workspace packages live in, relative to the project |
| [`foundation.utils`](#foundationutils) `.name` / `.import` / `.create` | `<app>_utils` / `package:<name>/<name>.dart` / `true` | Shared utils package |
| `foundation.utils.module_name` | `<UtilsPascal>Module` | The utils package's `@module` class |
| [`foundation.localization`](#foundationlocalization) `.name` / `.import` / `.create` | `<app>_localization` / `package:<name>/<name>.dart` / `true` | Localization package; other keys go to `slang.yaml` |
| [`foundation.theme`](#foundationtheme) `.name` / `.import` / `.create` | `<app>_theme` / `package:<name>/<name>.dart` / `true` | Theme package; classes `<Base>Theme`, `<Base>ThemeData`, … |
| [`foundation.router`](#foundationrouter) `.name` / `.import` / `.create` | `<app>_router` / `package:<name>/<name>.dart` / `true` | Router package; classes `<NamePascal>Base` / `<NamePascal>Refresh` |
| [`foundation.open_source_licenses`](#foundationopen_source_licenses) `.name` / `.import` / `.create` | `open_source_licenses` / `package:<name>/<name>.dart` / `true` | License screen package; not added to the app |
| [`foundation.network`](#foundationnetwork) `.name` / `.import` / `.create` | `<app>_network` / `package:<name>/<name>.dart` / `true` | Network package |
| `foundation.network.module_name` | `<NetworkPascal>Module` | The network package's `@module` class |
| `foundation.network.call_adapter_name` | `AppCallAdapter` | The app's Retrofit call adapter class |
| `foundation.network.auth_interceptor` | `true` | Auth interceptor and `noAuthDio` |
| [`foundation.network.graphql`](#graphql) | `false` | A separate GraphQL Dio and dio_graphql |
| `foundation.network.graphql_call_adapter_name` | `AppGraphqlCallAdapter` | The app's dio_graphql call adapter class |
| [`foundation.overwrite_analysis_options`](#analysis-options) | `true` | Replace existing `analysis_options.yaml` files |
| [`foundation.use_root_analysis`](#analysis-options) | `true` | Monorepo apps and their packages include the root's `analysis_options.yaml` |

### Entity type

`entity_type` decides what [`add-repo`](#add-repo) and [`add-entity`](#add-entity) generate for an entity:

| Value | `domain/entities/` | `data/models/` | Repository |
|---|---|---|---|
| `implements` (default) | `abstract class OrderEntity {}` | `@freezed OrderModel implements OrderEntity`, with `fromJson` | Returns the model as the entity |
| `mapping` | `@freezed OrderEntity`, no JSON | `@freezed OrderModel` with `fromJson`, plus `extension OrderModelMapper { OrderEntity toEntity() }` | `.map((model) => model.toEntity())` |
| `domain` | `@freezed OrderEntity` with `fromJson` | None | Returns the entity; Retrofit parses it directly |

```yaml
clean-helper:
  entity_type: mapping
```

It only affects files generated from then on; existing entities and models are left alone. Request models are always in `data/models/requests/`.

### Default data source

`default_data_source` is the datasource [`add-repo`](#add-repo) generates when neither `--rest` nor `--gql` is given:

| Value | Datasource |
|---|---|
| `rest` (default) | `rest_<name>_data_source.dart`: Retrofit on the default `Dio`, plus `<feature>_api_paths.dart` |
| `gql` | `gql_<name>_data_source.dart`: dio_graphql on the `@Named(GraphqlDIKeys.dio)` Dio; needs [`graphql`](#graphql) |

```yaml
clean-helper:
  default_data_source: gql
  foundation:
    network:
      graphql: true
```

### Workspace packages

`foundation.utils`, `foundation.localization`, `foundation.router`, `foundation.theme`, `foundation.open_source_licenses` and `foundation.network` each describe one workspace package. `foundation.dir` (default `foundation`) is the folder they're created in and looked up from, relative to the project — the app for `init` and the other app commands, the current directory for `create-foundation`:

- **`name` and `import`.** If only `import` is given, `name` is taken from it. If only `name` is given, the import is `package:<name>/<name>.dart`. The barrel file is written at the path in `import`.
- **`create`** (default `true`). With `true`, `init` generates the package in `foundation/<name>/` and lists it under `workspace:` in the app's pubspec. With `false`, the package already exists elsewhere in the workspace, for example at a monorepo root, so the app only depends on it. If nothing is created, the app's pubspec gets no `workspace:` key; give the app `resolution: workspace` yourself.
- **Dependencies.** Every package except the open-source licenses one is added as a dependency without `path:`, and pub resolves it from the workspace.
- **Build steps.** `init` runs slang and build_runner only in packages it creates. For packages elsewhere, use [`create-foundation`](#create-foundation) or [melos](#add-melos-config).

### `foundation.utils`

The package that every generated layer imports shared code from: `Failure`, `UseCaseBase`, `safeExecuteTask`, `AppLogger`, `ContextUtils` and so on.

- `module_name` names the `@module` class in `lib/src/di/<name>_module.dart` that registers `BlocObserver`.

### `foundation.localization`

The slang package that `MainApp` and `InitService` import. Every key other than `name`, `import` and `create` goes to the package's `slang.yaml`, overriding these defaults:

```yaml
base_locale: en
fallback_strategy: base_locale
input_directory: assets/locales
input_file_pattern: .locale.json
output_directory: lib/src/generated    # must be inside lib/
output_file_name: locales.g.dart
translate_var: locales
```

The first locale file is `<input_directory>/<base_locale><input_file_pattern>`. The barrel exports the generated file, and `translate_var` is the variable `String.tr` uses.

### `foundation.router`

The package with the router interface and refresh notifier, used by `<AppPascal>Router` and every feature router. Its files and classes are named after the package:

| File | Class |
|---|---|
| `lib/src/<name>_base.dart` | `<NamePascal>Base`: `routes`, `refreshStreams`, `redirect`, `priority`; `<NamePascal>Priority`: the `gate` / `shell` / `feature` / `fallback` bands |
| `lib/src/<name>_refresh.dart` | `<NamePascal>Refresh`: merges the routers' refresh streams for go_router |

The default is `<app>_router`: an app called `food` gets `food_router`, with `FoodRouterBase`, `FoodRouterPriority` and `FoodRouterRefresh` in `lib/src/food_router_base.dart` and `lib/src/food_router_refresh.dart`.

### `foundation.theme`

The theme package: adaptive light / dark design tokens, wired into `MaterialApp`. Its classes and files are named after the package name without `_theme` (`<Base>`; `workspace_theme` gives `Workspace`):

| File | Contents |
|---|---|
| `lib/src/<base>_theme_data.dart` | `<Base>ThemeData`, the token container (`brandColor`); add your token groups here |
| `lib/src/adaptive_color.dart` | `AdaptiveColor`, a `Color` that resolves to its `light` or `dark` value at read time |
| `lib/src/<base>_theme.dart` | `<Base>Theme`, placed above `MaterialApp`; `<Base>Theme.of(context)` / `scopeOf(context)` |
| `lib/src/<base>_theme_scope.dart` | The `InheritedWidget` with the theme, brightness and theme mode |
| `lib/src/theme_manager/theme_resolver.dart` | `ThemeResolver.instance.setThemeMode(...)`: the effective brightness from the platform plus an in-app `ThemeMode` |
| `lib/src/<base>_material_theme.dart` | `<base>MaterialThemeData(data, brightness:)`, which maps the tokens to Material `ThemeData` |

The app gets `lib/core/theme/app_theme.dart` (`appTheme()`, your token values), and `MainApp` wraps the app in `<Base>Theme`, passing `theme`, `darkTheme` and `themeMode` to `MaterialApp`.

### `foundation.open_source_licenses`

A license screen for the data melos [`generate_license`](#add-melos-config) writes with `dart_pubspec_licenses`. Its name doesn't depend on the app: the default is `open_source_licenses` in every project.

| File | Contents |
|---|---|
| `lib/src/models/oss_package.dart` | `OssPackage` (freezed): one package — name, version, authors, links, dependencies, SPDX ids, license text |
| `lib/src/models/oss_license_catalog.dart` | `OssLicenseCatalog`: the app plus its packages; what ships in the app, direct / dev / transitive, who uses what, the license mix |
| `lib/src/oss_licenses_strings.dart` | `OssLicensesStrings` (freezed): every label, English by default; pass a translated instance |
| `lib/src/ui/oss_licenses_page.dart` | `OssLicensesPage`: search, scope and license filters; list and details side by side on wide screens |
| `lib/src/ui/oss_package_details.dart`, `oss_widgets.dart` | The details view and shared widgets (`OssTag`, `OssPackageTags`, …) |
| `test/<name>_test.dart` | Catalog and widget tests |
| `README.md` | Setup (`buildOssCatalog()`, mapping `dart_pubspec_licenses`' `Package` to `OssPackage`) and usage |

It depends on Flutter, `material_ui` and `freezed_annotation` only. `init` doesn't add it to the app: run `flutter pub add open_source_licenses`, which also makes `generate_license` run in the app, map the generated `Package` list to `OssPackage`s and open `OssLicensesPage(catalog: OssLicenseCatalog(app: …, packages: …))`.

### `foundation.network`

The network package that [`add-network-module`](#add-network-module) creates. It's an injectable micro-package:

| File | Contents |
|---|---|
| `lib/src/models/network_config.dart` | `@freezed` `NetworkConfig`: base URL, timeouts and headers; each app registers one |
| `lib/src/di/<name>_module.dart` | `@Named(NetworkDIKeys.baseOptions)` `BaseOptions` from `NetworkConfig`, `Dio` (+ `noAuthDio`), `noBaseOptionsDio`, and `RetrofitLogger` registered as `ParseErrorLogger` |
| `lib/src/interceptors/auth_interceptor.dart` | Abstract `AuthInterceptor` (with `auth_interceptor`) |
| `lib/src/network_di_keys.dart` | `NetworkDIKeys`: `baseOptions` (`<networkCamel>BaseOptions`), `noBaseOptionsDio`, and `noAuthDio` (with `auth_interceptor`) |
| `lib/src/utils/retrofit_logger.dart` | `RetrofitLogger`, which logs Retrofit parse errors through `dart:developer` |

- **`module_name`** names the `@module` class.
- **`auth_interceptor: true`** (the default) adds token handling: the abstract `AuthInterceptor` attaches the token, refreshes it once on a 401 (concurrent failures share one refresh) and retries the request. It also adds a `@Named(NetworkDIKeys.noAuthDio)` Dio without that interceptor, used for the refresh call. The app implements `AppAuthInterceptor`.
- **`auth_interceptor: false`** gives `Dio` only the Dio Lens interceptor.
- **`call_adapter_name`** names the app's call adapter (default `AppCallAdapter`).

- **`noBaseOptionsDio`** (always): a `@Named(NetworkDIKeys.noBaseOptionsDio)` Dio without `BaseOptions` (no base URL, timeouts or headers), e.g. for absolute URLs on other hosts.
- **Named `BaseOptions`:** the package's `BaseOptions` is registered as `@Named(NetworkDIKeys.baseOptions)`, so the app can register its own unnamed `BaseOptions` without a clash. Each Dio's Dio Lens name is its DI key (`api` for the main one).

The package depends on nothing else in the workspace. Error handling lives in the app: `AppCallAdapter` turns failed calls into `ApiFailure`, using `ErrorModel.tryParse` on the response body.

#### GraphQL

`graphql: true` (default `false`) gives the package a GraphQL client of its own, next to the REST one, for [dio_graphql](https://pub.dev/packages/dio_graphql). `init` and `add-network-module` then also install `dio_graphql` and dev `dio_graphql_generator` in the app, and the package depends on `dio_graphql`:

| File | Contents |
|---|---|
| `lib/src/graphql/graphql_di_keys.dart` | `GraphqlDIKeys`: `config` / `baseOptions` (`<networkCamel>GraphqlConfig` / `…GraphqlBaseOptions`), `dio` (`graphqlDio`), and `noAuthDio` (`noAuthGraphqlDio`, with `auth_interceptor`) |
| `lib/src/di/<name>_graphql_module.dart` | `<NetworkPascal>GraphqlModule`: GraphQL `BaseOptions` from the app's `@Named(GraphqlDIKeys.config)` `NetworkConfig`, the `@Named(GraphqlDIKeys.dio)` Dio (+ `noAuthDio`) with Dio Lens, and `GraphqlLogger` as dio_graphql's `ParseErrorLogger` |
| `lib/src/graphql/graphql_auth_interceptor.dart` | Abstract `GraphqlAuthInterceptor`, a dio_graphql `GqlInterceptor` (with `auth_interceptor`) |
| `lib/src/graphql/graphql_logger.dart` | `GraphqlLogger`, which logs dio_graphql parse errors through `dart:developer` |

- **Separate Dio:** the GraphQL Dio has its own `BaseOptions` (its base URL is the GraphQL endpoint, `ApiPaths.graphqlUrl`), interceptors and Dio Lens name, so REST interceptors never see GraphQL operations. Dio Lens shows its requests as GraphQL.
- **Auth:** `GraphqlAuthInterceptor` adds the token to every operation and, when a result has HTTP 401 or an `UNAUTHENTICATED` error code (override `shouldRefresh`), refreshes it once (concurrent failures share one refresh) and retries the operation once through `noAuthDio`. The app implements `AppGraphqlAuthInterceptor`.
- **`graphql_call_adapter_name`** names the app's GraphQL call adapter (default `AppGraphqlCallAdapter`).

### Analysis options

The lint rules are written once, and every other `analysis_options.yaml` only includes that file:

| | `use_root_analysis: false` | `use_root_analysis: true` (default) |
|---|---|---|
| App (`init`) | Full rules | `include:` the workspace root's file, which gets the full rules |
| Packages under the app's `foundation/` | `include:` the app's file | `include:` the workspace root's file |
| Packages under `create-foundation`' directory | `include:` that directory's file, which gets the full rules | Same |

- **`use_root_analysis`** only matters in a monorepo app, where there's a root above the app. A single project always gets the left-hand column.
- **`overwrite_analysis_options: true`** (the default) means these files are rewritten every time `init`, `create-foundation` or `add-network-module` runs, including the include files of packages that already exist. With **`false`**, existing files are kept and only missing ones are written.
- Both keys can also sit directly under `clean-helper:`.

---

## Monorepos

clean-helper works with a pub workspace that has several apps and shared packages.

### Choosing an app

Run commands from the workspace root. If the current directory has no `lib/`, clean-helper reads `mono_repo_apps` from its `pubspec.yaml` and switches into the chosen app:

- With one app declared, it's used automatically.
- With several, you're prompted. Or pass `--scope=<folder name>` before the command:

  ```bash
  clean-helper --scope=consumer add-feature trip_detail
  ```

  If two apps share a folder name, you're prompted between just those. If none matches, the available names are listed.
- With no `lib/` and no `mono_repo_apps`, the command stops with setup instructions.

> **The workspace root must not have a `lib/` folder.** A folder with `lib/` is always treated as a single app, even if its pubspec declares `mono_repo_apps`, and `--scope` is ignored there. A root made with `flutter create` has a `lib/` (and `android/`, `ios/`, …). Delete them, or create the root pubspec by hand, before running commands from it; otherwise `init` scaffolds the root itself as an app.

[`add-config`](#add-config), [`add-melos-config`](#add-melos-config), [`add-vscode-extensions`](#add-vscode-extensions), [`add-agent-context`](#add-agent-context), [`create-foundation`](#create-foundation) and [`list-mono-repo-apps`](#list-mono-repo-apps) always work on the current directory and never switch into an app.

### Setting up shared packages

1. Make sure the workspace root has no `lib/` folder (see above). Then, in the root pubspec, run `clean-helper add-config`, then set the package names, and set `create: false` for the packages the apps will share.
2. Run `clean-helper create-foundation` at the root. It creates the packages in `foundation/`, lists them under `workspace:` and builds them.
3. For each app, add `resolution: workspace` to its pubspec and list it under the root's `workspace:`.
4. Run `clean-helper --scope=<app> init` for each app. The app depends on the shared packages, and with `use_root_analysis` it includes the root's lint rules.
5. Optionally, run `clean-helper add-melos-config` and `clean-helper add-vscode-extensions` at the root.

Run `clean-helper list-mono-repo-apps` at any point to check how the configuration resolves.

---

## The generated project

### Layout after `init`

```
lib/
├── main.dart
├── app/
│   ├── bootstrap.dart         binding, InitService().init(), runApp
│   ├── init_service.dart      locale, DI, BlocObserver, DioLens
│   ├── main_app.dart          MaterialApp.router + TranslationProvider
│   ├── di/                    di_container.dart (GetIt), di_initializer.dart (@InjectableInit), app_module.dart
│   ├── navigation/            <feature>_navigation_impl.dart
│   └── router/                <app>_router.dart, <app>_router_redirect.dart, <app>_router_module.dart
├── core/
│   ├── di/                    core_module.dart (PackageInfo), test_environment_core_module.dart
│   ├── theme/                 app_theme.dart (appTheme(): your design tokens)
│   ├── data/models/           error_model.dart
│   └── network/               constants/api_paths.dart, di/network_config_module.dart,
│                              di/test_environment_network_config_module.dart,
│                              adapters/app_call_adapter.dart, failures/api_failure.dart,
│                              interceptors/app_auth_interceptor.dart
│                              (+ GraphQL files with foundation.network.graphql)
├── features/home/             see add-feature
└── generated/flutter_gen/     assets and colors
foundation/
├── <app>_localization/
├── <app>_network/
├── <app>_router/
├── <app>_theme/
├── <app>_utils/
└── open_source_licenses/
assets/colors/colors.xml
build.yaml
```

### Workspace packages

| Package | Contents |
|---|---|
| Router (`<app>_router`) | `<NamePascal>Base`, the interface every feature router implements, and `<NamePascal>Refresh` |
| Localization (`<app>_localization`) | `slang.yaml`, the first locale file, the `String.tr` extension and the generated translations |
| Utils (`<app>_utils`) | `Failure`, `UseCaseBase`, `AppLogger`, `AppBlocObserver`, `ContextUtils`, `Debouncer`, `safeCast`, `safeExecute`, `safeExecuteTask`, `listToModelList`, `getCurrentFunctionName`, `JsonDecodeFactory`, and an injectable micro-package that registers `BlocObserver` |
| Theme (`<app>_theme`) | `<Base>ThemeData`, `AdaptiveColor`, `<Base>Theme`, `ThemeResolver` and the mapping to Material `ThemeData`; see [`foundation.theme`](#foundationtheme) |
| Open-source licenses (`open_source_licenses`) | `OssLicensesPage`, `OssLicenseCatalog`, `OssPackage`, `OssLicensesStrings`; see [`foundation.open_source_licenses`](#foundationopen_source_licenses) |
| Network (`<app>_network`) | `NetworkConfig`, `Dio` (+ `noAuthDio`, `noBaseOptionsDio`), `RetrofitLogger` and the abstract `AuthInterceptor`, as an injectable micro-package; with `graphql`, also the GraphQL Dio, `GraphqlLogger` and `GraphqlAuthInterceptor` |

The app's `@InjectableInit` pulls in the utils and network micro-packages through `externalPackageModulesAfter`, so build_runner must run in those packages before the app. `init`, `bootstrap`, `create-foundation` and `tools/bootstrap.dart` do this in that order.

### Architecture

```
Feature
├── presentation/   page provider → page; bloc (@injectable, freezed events and states)
├── domain/         entities, repository interfaces, params, use cases — no Flutter
└── data/           models (@freezed), datasources (Retrofit), repository implementations
```

- **Routing:** go_router. `<AppPascal>Router` in `lib/app/router/<app>_router.dart` builds the `GoRouter`. Each feature router implements the router package's `<RouterPascal>Base`, and `<AppPascal>RouterModule` collects them, sorted by `priority` (lower first).
- **DI:** get_it and injectable. `diContainer` lives in `lib/app/di/di_container.dart`, and the packages register themselves as micro-packages. DI runs in an injectable environment (`dev`, `prod` or `test`); see [Environments](#environments).
- **Errors:** fpdart and `Failure`. Retrofit calls go through the app's call adapter, so failures come back as `Left(Failure)` (an `ApiFailure` for HTTP errors) rather than exceptions.
- **Serialization:** freezed and json_serializable.
- **Localization:** slang, in the localization package.
- **Assets:** flutter_gen, configured in `build.yaml`.
- **Material:** generated code imports [`material_ui`](https://pub.dev/packages/material_ui) instead of `package:flutter/material.dart`, avoiding deprecated Material APIs. Feature routes use `pageBuilder` with a `MaterialPage`.
- **Theming:** the theme package; see [`foundation.theme`](#foundationtheme).

---

## Using the generated code

`TaskEither` is lazy: nothing runs until `.run()`. You can compose it with `map`, `flatMap` and `orElse` before running:

```dart
final result = await getOrderUseCase(params).run();   // Either<Failure, OrderEntity>
result.fold(
  (failure) => emit(.error(failure.message)),
  (order) => emit(.loaded(order)),
);
```

### Environments

`diInitializer` takes an `environment`, and only registrations that are untagged or tagged with it are registered. `InitService.init` uses `Environment.prod` in release builds and `Environment.dev` otherwise. Pass another one to override that: `InitService().init(environment: Environment.test)`.

Registrations that need a real device or backend are tagged `@dev` and `@prod`, and `@test` modules provide stand-ins:

| `@dev` / `@prod` | `@test` stand-in |
|---|---|
| `CoreModule.packageInfo` (`PackageInfo.fromPlatform()`) | `TestEnvironmentCoreModule`: a fixed `PackageInfo` (`<app>_test`) |
| `NetworkConfigModule.networkConfig` (`ApiPaths.baseUrl`) | `TestEnvironmentNetworkConfigModule`: `NetworkConfig(baseUrl: 'http://localhost/')` |

To add your own, tag the real registration `@dev` / `@prod` and the stand-in `@test`. Tag each member: a tag on a module class doesn't apply to its members.

In tests, start DI with `await diInitializer(diContainer, environment: Environment.test)`. Import injectable with `show Environment`, because its `@test` annotation clashes with `flutter_test`'s `test()`.

### Use cases

`UseCaseBase.call` is declared as `FutureOr<TaskEither<Failure, T>>`, so a use case can do async work before building its `TaskEither`. Generated use cases return `TaskEither` directly. When you call through the `UseCaseBase` type, await it first: `await (await useCase(params)).run()`.

---

## Requirements

- Dart SDK `^3.13.4` to run clean-helper, plus a Flutter SDK.
- The network package uses `dio_lens`, which needs Dart `^3.13.7` (Flutter 3.47.8+) in the target project. Generated code uses `material_ui`.
- Run commands from a Flutter project root (with `pubspec.yaml` and `lib/`), or from a workspace root that declares `mono_repo_apps`.
- [fvm](https://fvm.app) is optional and used automatically when installed.

Release notes: [CHANGELOG.md](CHANGELOG.md).

---

## Sample configuration

Every key, with what it does and its default in the `##` comment above it. Commented-out options use a single `#`. Keep comments indented inside the block. [`add-config`](#add-config) writes the same block with default values.

```yaml
clean-helper:
  ## Stamped by `init`; every command warns when it differs from the running tool.
  version: 3.0.0

  ## Monorepo only: app folders, relative to this pubspec. Commands run from
  ## here switch into one of them (pick with --scope=<folder name>).
  mono_repo_apps:
    - apps/consumer
    - apps/organizer

  ## Monorepo only (read from the root pubspec). Same as foundation.use_root_analysis.
  # use_root_analysis: false

  ## How domain entities relate to data models (add-repo, add-entity).
  ## implements: abstract entity; the freezed model implements it.
  ## mapping: freezed entity; the freezed JSON model maps to it with toEntity().
  ## domain: freezed entity with fromJson; no model, Retrofit parses the entity.
  ## Default: implements.
  entity_type: implements

  ## The datasource add-repo generates; --rest / --gql override it.
  ## rest: Retrofit on the default Dio.
  ## gql: dio_graphql on the GraphQL Dio (needs foundation.network.graphql).
  ## Default: rest.
  default_data_source: rest

  ## Workspace packages and the folder they live in.
  foundation:
    ## Folder the packages are created in and looked up from, relative to the
    ## project (create-foundation: the current directory). Default: foundation.
    dir: foundation

    ## Shared code: Failure, UseCaseBase, safeExecuteTask, AppLogger, …
    utils:
      ## Package name. Default: <app>_utils.
      name: my_app_utils
      ## Barrel import; init writes the barrel at this path.
      ## Default: package:<name>/<name>.dart.
      import: package:my_app_utils/my_app_utils.dart
      ## false: init doesn't generate it; it already exists in the workspace.
      ## Default: true. create-foundation ignores this.
      create: true
      ## The @module class that registers BlocObserver. Default: <UtilsPascal>Module.
      module_name: MyAppUtilsModule

    ## slang translations, used by MainApp and InitService.
    localization:
      ## Package name. Default: <app>_localization.
      name: my_app_locales
      ## Barrel import. Default: package:<name>/<name>.dart.
      import: package:my_app_locales/my_app_locales.dart
      ## Same as utils.create.
      create: true
      ## Every key below is written to the package's slang.yaml.
      ## Default locale; the first locale file is <base_locale><input_file_pattern>.
      base_locale: en
      fallback_strategy: base_locale
      ## Where the locale files live, inside the package.
      input_directory: assets/locales
      input_file_pattern: .locale.json
      ## Generated code; must be inside lib/. The barrel exports it.
      output_directory: lib/src/generated
      output_file_name: locales.g.dart
      ## Variable used for translations (locales.general.…), in String.tr.
      translate_var: locales

    ## <RouterPascal>Base / <RouterPascal>Refresh (<App>RouterBase by default),
    ## used by <AppPascal>Router and feature routers.
    router:
      ## Package name. Default: <app>_router.
      name: my_app_router
      ## Barrel import. Default: package:<name>/<name>.dart.
      import: package:my_app_router/my_app_router.dart
      ## Same as utils.create.
      create: true

    ## Adaptive light/dark design tokens (<Base>ThemeData, AdaptiveColor) and
    ## <Base>Theme above MaterialApp; <Base> is the name without `_theme`.
    theme:
      ## Package name. Default: <app>_theme.
      name: my_app_theme
      ## Barrel import. Default: package:<name>/<name>.dart.
      import: package:my_app_theme/my_app_theme.dart
      ## Same as utils.create.
      create: true

    ## License screen (OssLicensesPage, OssLicenseCatalog) for the data
    ## melos generate_license writes with dart_pubspec_licenses. Not added to
    ## the app's dependencies.
    open_source_licenses:
      ## Package name; the same in every app. Default: open_source_licenses.
      name: open_source_licenses
      ## Barrel import. Default: package:<name>/<name>.dart.
      import: package:open_source_licenses/open_source_licenses.dart
      ## Same as utils.create.
      create: true

    ## Dio, NetworkConfig and the auth interceptor, created by
    ## add-network-module / init.
    network:
      ## Package name. Default: <app>_network.
      name: my_app_network
      ## Barrel import. Default: package:<name>/<name>.dart.
      import: package:my_app_network/my_app_network.dart
      ## Same as utils.create.
      create: true
      ## The package's @module class. Default: <NetworkPascal>Module.
      module_name: MyAppNetworkModule
      ## The app's Retrofit call adapter (lib/core/network/adapters/), which
      ## turns errors into ApiFailure; used by add-repo in
      ## @RestApi(callAdapter: …). Default: AppCallAdapter.
      call_adapter_name: MyAppCallAdapter
      ## Token handling: abstract AuthInterceptor + noAuthDio in the package,
      ## AppAuthInterceptor in the app. Default: true.
      auth_interceptor: true
      ## GraphQL client: a GraphQL Dio (GraphqlDIKeys) in the package,
      ## dio_graphql + dio_graphql_generator, GraphqlConfigModule and a
      ## GraphQL call adapter in the app. Default: false.
      graphql: true
      ## The app's dio_graphql call adapter (lib/core/network/adapters/), which
      ## turns GraphQL errors into GraphqlFailure; used by add-repo --gql in
      ## @GraphQLApi(callAdapter: …). Default: AppGraphqlCallAdapter.
      graphql_call_adapter_name: MyAppGraphqlCallAdapter

    ## true: init and create-foundation replace existing analysis_options.yaml
    ## files with the generated ones. false: existing files are kept.
    ## Default: true.
    overwrite_analysis_options: true

    ## Monorepo only. true: apps and packages include the workspace root's
    ## analysis_options.yaml. false: the nearest project's. Default: true.
    use_root_analysis: true
```
