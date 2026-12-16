# Fluffold

Fluffold is a command-line tool that creates Flutter projects with a shared folder
structure, installs common dependencies, and generates starter files for routing,
dependency injection, and styles. Choose Bloc, Riverpod, or Provider for your
project's state management.

## Requirements

- A working [Flutter SDK installation](https://docs.flutter.dev/install), with
  `flutter` and `dart` available in your terminal.
- Dart **3.11.5 or later, below 4.0.0**. Check with `dart --version`.
- Git available in your terminal and internet access to download packages.
- A configured device, emulator, or browser target when you are ready to run the app.

Use `flutter doctor` to check your Flutter setup. Fluffold's `doctor` and
`setup-path` commands currently support Windows only.

## Install

Install Fluffold globally so you can use it from any directory:

```sh
dart pub global activate fluffold
fluffold --help
```

This installs the CLI. You do not need to add `fluffold` to your Flutter app's
dependencies. To update it later, run the activation command again.

If your terminal cannot find `fluffold`, follow [PATH setup](#path-setup).

## Create your first app

### 1. Create a project

From the directory where you want the new project folder, run:

```sh
fluffold create my_app --state bloc
```

Use a Flutter project name such as `my_app` (lowercase words separated by
underscores). Fluffold runs `flutter create my_app`, installs the dependencies
listed below, and creates the project folders. Wait for project creation and
dependency installation to finish before continuing.

Replace `bloc` with `riverpod` or `provider` to choose another state management
package. If you omit `--state`, Fluffold asks you to choose in the terminal:

```sh
fluffold create my_app
```

There is no default state management choice. Use `--state` when running without
interactive input.

### 2. Generate the starter files

> **Before generating:** Back up or commit changes in an existing project.
> Generation replaces `lib/main.dart` whenever it reaches that step, even without
> `--force`. Existing foundational files cause generation to stop unless you use
> `--force`, which allows those files to be overwritten too.

Enter the new Flutter project and generate its foundational files:

```sh
cd my_app
fluffold generate-files
```

Run this command from the directory containing the app's `pubspec.yaml`.
Fluffold reads the project name and detects the state management package there;
you do not pass `--state` to `generate-files`.

### 3. Add the app theme

The current generator imports `app_theme.dart` in `lib/main.dart` but does not
create it. Before running the app, create
`lib/core/styles/app_theme.dart` and paste in this minimal theme:

```dart
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = ThemeData.light();
  static final ThemeData dark = ThemeData.dark();
}
```

You can customize these themes later using the generated colors and text styles.

### 4. Run the app

With a device, emulator, or browser target available, run:

```sh
flutter run
```

Choose a target if Flutter prompts you. After completing the theme step, you
should see **Welcome to your Flutter app!** on the starter home screen. The app
uses `go_router`, initializes the service locator, and follows the system's light
or dark theme.

## What Fluffold creates

Project creation installs these dependencies through `flutter pub add`:

| Package | Purpose |
| --- | --- |
| `go_router` | App routing |
| `get_it` | Dependency registration and lookup |
| `flutter_dotenv` | Available for your environment configuration |
| `flutter_secure_storage` | Available for secure storage |
| Your selected state package | Bloc, Riverpod, or Provider |

The commands perform separate steps: `create` creates the Flutter app, installs
packages, and creates folders; `generate-files` writes the starter Dart files.
After both commands and the manual theme step, the relevant structure is:

```text
lib/
├── main.dart                    # Replaced by generate-files
├── core/
│   ├── constants/
│   ├── router/
│   │   └── app_routes.dart
│   ├── services/
│   │   └── service_locator.dart
│   ├── styles/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart       # Add manually in step 3
│   └── utils/
├── features/
└── shared/
    └── widgets/
```

### State management choices

| `--state` value | Installed package | Generated setup |
| --- | --- | --- |
| `bloc` | `flutter_bloc` | Instructions in `main.dart` for adding your first Bloc or Cubit |
| `riverpod` | `flutter_riverpod` | `ProviderScope` around the app and a `ConsumerWidget` root |
| `provider` | `provider` | Instructions in `main.dart` for adding your first `ChangeNotifier` |

The output is a starting point for your app. Add your own features, state classes,
service registrations, and routes. Installing `flutter_dotenv` and
`flutter_secure_storage` does not create an `.env` file or configure storage for
you.

## Command reference

| Command | Behavior |
| --- | --- |
| `fluffold create <project_name>` | Create a project and prompt for state management |
| `fluffold create <project_name> --state <choice>` | Create a project with `bloc`, `riverpod`, or `provider`; `-s` is the short option |
| `fluffold generate-files` | Generate foundational files and replace `main.dart`; stop if a foundational file already exists |
| `fluffold generate-files --force` | Allow overwriting foundational files as well as `main.dart`; `-f` is the short option |
| `fluffold doctor` | Check Dart, Flutter, Git, the global Fluffold installation, and missing CLI PATH entries (Windows only) |
| `fluffold setup-path` | Add existing Dart CLI tool directories to your saved Windows user PATH |

Get help for the CLI or an individual command:

```sh
fluffold --help
fluffold help create
fluffold help generate-files
fluffold help doctor
fluffold help setup-path
```

## PATH setup

If installation succeeds but `fluffold` is not recognized, you can still invoke
the activated CLI through Dart:

```sh
dart pub global run fluffold:fluffold --help
```

### Windows

Run the PATH helper without needing `fluffold` on PATH first:

```powershell
dart pub global run fluffold:fluffold setup-path
```

Restart your terminal afterward, including the terminal host or IDE if needed.
Then check the environment:

```powershell
fluffold doctor
```

`setup-path` adds existing tool directories to your saved **user** PATH and keeps
existing entries. It respects `DART_DATA_HOME` and `PUB_CACHE`; the defaults are
`%LOCALAPPDATA%\Dart\install\bin` and `%LOCALAPPDATA%\Pub\Cache\bin`. It does not
install Dart or Flutter, or add SDK folders to PATH.

In an interactive terminal, `doctor` offers to fix missing CLI PATH entries;
pressing Enter declines. With redirected input, it prints instructions without
prompting. Exit code `0` means success; `1` means unresolved checks or setup
failure. Extra positional arguments to either command are usage errors (`64`).

### macOS and Linux

Add your pub cache's `bin` directory to your shell's PATH. Its default location is
`$HOME/.pub-cache/bin`; if you set `PUB_CACHE`, use that directory's `bin` folder.
See Dart's [global executable PATH instructions](https://dart.dev/tools/pub/cmd/pub-global#running-a-script-from-your-path).
The `doctor` and `setup-path` helpers do not support these platforms.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| `dart` or `flutter` is not recognized | Complete the Flutter SDK setup and make the commands available on PATH before installing or using Fluffold. |
| `No pubspec.yaml found.` | Change into your Flutter app's root directory, then run `fluffold generate-files`. |
| `No supported state management package found.` | Add your chosen package with `flutter pub add flutter_bloc`, `flutter pub add flutter_riverpod`, or `flutter pub add provider`, then retry generation. |
| `File already exists. Overwriting is disabled.` | Review and back up existing files before deliberately rerunning with `--force`. Generation can leave files written before the conflict. |
| An import for `app_theme.dart` cannot be resolved | Complete [step 3](#3-add-the-app-theme) and create the theme file at the specified path. |
| Flutter cannot find a device | Start an emulator, connect a device, or configure another Flutter target. Use `flutter devices` to check available targets. |

When using `generate-files` in an existing Flutter app, install the common
dependencies from the table above and your chosen state management package first;
`generate-files` does not install dependencies. Keep only the intended state
management package where possible. If multiple supported packages are present,
detection checks `flutter_bloc`, then `flutter_riverpod`, then `provider`.
Review the replacement `main.dart` and merge any app-specific initialization you
need to keep.

## Links and license

- [Source code](https://github.com/panzerweb/fluffold)
- [Report an issue](https://github.com/panzerweb/fluffold/issues)
- [MIT license](https://github.com/panzerweb/fluffold/blob/main/LICENSE)
