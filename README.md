A sample command-line application with an entrypoint in `bin/`, library code
in `lib/`, and example unit test in `test/`.

• `dart run bin/fluffold.dart create my_app`: Compiles and executes your Dart script directly without needing to build a standalone executable first.
	• Everything after bin/fluffold.dart (create and my_app) is passed into your program's main(List<String> arguments) function as input arguments so your tool knows to scaffold my_app.

Commands
```
Creates the project:
fluffold create app_name | Creates the Flutter project as default.
fluffold create app_name --state stateName | Declares the state management (bloc, riverpod, provider).

Build the foundational files such as service_locator, routing, and more:

fluffold generate-files | Generate the core files such as routing, dependency injection, styles.
fluffold generate-files --force | Overwrite existing files related.
```

Usual Sequence
```
fluffold create my_app

cd my_app

fluffold generate-files
```

---
# Environment checks (Windows)

```powershell
fluffold doctor
fluffold setup-path
```

`doctor` checks Dart, Flutter, Git, the global Fluffold installation, and existing
Dart CLI tool directories missing from the current PATH. In an interactive
terminal it offers to configure PATH; Enter defaults to no. With redirected
input it prints instructions without prompting.

`setup-path` adds existing tool directories to your saved Windows **user** PATH.
It preserves existing entries and skips directories already in the saved user
or machine PATH. It respects `DART_DATA_HOME` and `PUB_CACHE`; the default tool
directories are `%LOCALAPPDATA%\Dart\install\bin` and
`%LOCALAPPDATA%\Pub\Cache\bin`. It does not install SDKs or configure SDK folders.
Restart your terminal after setup (including the terminal host or IDE if needed).
Both commands currently support Windows only. Exit code `0` means success; `1`
means unresolved checks or setup failure. Extra arguments are usage errors (`64`).

While developing, or if `fluffold` is not yet on PATH, run from this repository:

```powershell
dart run bin/fluffold.dart doctor
dart run bin/fluffold.dart setup-path
```

For a global pub activation, you can also use
`dart pub global run fluffold:fluffold setup-path`.

# Configure Path manually
```
$directories = @(
    "$env:LOCALAPPDATA\Dart\install\bin",
    "$env:LOCALAPPDATA\Pub\Cache\bin"
)

$userPath = [Environment]::GetEnvironmentVariable(
    "Path",
    "User"
)

$entries = @(
    $userPath -split ";" | Where-Object { $_ }
)

foreach ($directory in $directories) {
    if ($entries -notcontains $directory) {
        $entries += $directory
        Write-Host "Added to PATH: $directory"
    }
}

[Environment]::SetEnvironmentVariable(
    "Path",
    ($entries -join ";"),
    "User"
)

# Update the current terminal session as well.
foreach ($directory in $directories) {
    if (($env:Path -split ";") -notcontains $directory) {
        $env:Path += ";$directory"
    }
}

Write-Host "Dart CLI PATH configuration completed."
```

---

For development, I recommend running your source directly so every new invocation picks up saved changes. Dart supports executing source files directly. Dart documentation

You can paste this helper into PowerShell:

function fluffold-dev {
    $sourceRoot = 'C:\Users\Admin\OneDrive\Documents\Coding Projects\fluffold'

    dart "--packages=$sourceRoot\.dart_tool\package_config.json" `
        "$sourceRoot\bin\fluffold.dart" @args
}

Then, inside your test Flutter project:

fluffold-dev generate-files --force

This uses your latest Fluffold source while keeping the Flutter project as the current directory. The explicit --packages points Dart to Fluffold’s dependencies.

Use fluffold-dev while editing and fluffold when checking the installed command. You won’t need to reinstall after every source change. The helper lasts for the current PowerShell session; putting it in your PowerShell profile makes it available in future sessions.
