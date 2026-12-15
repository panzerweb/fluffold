A sample command-line application with an entrypoint in `bin/`, library code
in `lib/`, and example unit test in `test/`.

• `dart run bin/fluffold.dart create my_app`: Compiles and executes your Dart script directly without needing to build a standalone executable first.
	• Everything after bin/fluffold.dart (create and my_app) is passed into your program's main(List<String> arguments) function as input arguments so your tool knows to scaffold my_app.

Commands
```
Creates the project:

fluffold create [app_name]
fluffold create [app_name] --state [state (bloc, riverpod, provider)]

Build the foundational files such as service_locator, routing, and more:

fluffold generate-files
fluffold generate-files --force
```

Usual Sequence
```
fluffold create my_app

cd my_app

fluffold generate-files
```