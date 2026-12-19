## Immediate Solution
To update the `fluffold` command with the latest code. Open powershell and type this command.

```powershell
Remove-Item -Recurse -Force .\.dart_tool\pub\bin\fluffold
```

Then reactivate:

```powershell
dart pub global activate --source path .
```