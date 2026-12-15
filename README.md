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