import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

typedef EnvironmentProcessRunner =
    Future<ProcessResult> Function(
      String executable,
      List<String> arguments, {
      required bool runInShell,
      Map<String, String>? environment,
    });

class EnvironmentCheck {
  final String label;
  final bool available;
  final String? problem;

  const EnvironmentCheck(this.label, this.available, [this.problem]);
}

class EnvironmentSetupException implements Exception {
  final String message;

  const EnvironmentSetupException(this.message);

  @override
  String toString() => message;
}

/// Shared Windows environment detection and user PATH configuration.
class EnvironmentService {
  final bool isWindows;
  final Map<String, String> environment;
  final EnvironmentProcessRunner _runProcess;
  final bool Function(String) _directoryExists;
  final bool Function(String) _fileExists;

  EnvironmentService({
    bool? isWindows,
    Map<String, String>? environment,
    EnvironmentProcessRunner? processRunner,
    bool Function(String)? directoryExists,
    bool Function(String)? fileExists,
  }) : isWindows = isWindows ?? Platform.isWindows,
       environment = Map.unmodifiable(environment ?? Platform.environment),
       _runProcess = processRunner ?? _defaultRunProcess,
       _directoryExists =
           directoryExists ?? ((path) => Directory(path).existsSync()),
       _fileExists = fileExists ?? ((path) => File(path).existsSync());

  static Future<ProcessResult> _defaultRunProcess(
    String executable,
    List<String> arguments, {
    required bool runInShell,
    Map<String, String>? environment,
  }) => Process.run(
    executable,
    arguments,
    runInShell: runInShell,
    environment: environment,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );

  String? _variable(String name) {
    for (final entry in environment.entries) {
      if (entry.key.toLowerCase() == name.toLowerCase()) {
        return entry.value.isEmpty ? null : entry.value;
      }
    }
    return null;
  }

  String _normalizePath(String value) {
    var expanded = value.trim().replaceAll(RegExp(r'^"|"$'), '');
    expanded = expanded.replaceAllMapped(
      RegExp(r'%([^%]+)%'),
      (match) => _variable(match[1]!) ?? match[0]!,
    );
    var normalized = p.windows.normalize(expanded);
    while (normalized.length > 3 && normalized.endsWith(r'\')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized.toLowerCase();
  }

  /// Only existing tool directories are offered for repair; never SDK folders.
  List<String> toolDirectories() {
    final localAppData = _variable('LOCALAPPDATA');
    final dartHome =
        _variable('DART_DATA_HOME') ??
        (localAppData == null ? null : p.windows.join(localAppData, 'Dart'));
    final pubCache =
        _variable('PUB_CACHE') ??
        (localAppData == null
            ? null
            : p.windows.join(localAppData, 'Pub', 'Cache'));
    final candidates = [
      if (dartHome != null) p.windows.join(dartHome, 'install', 'bin'),
      if (pubCache != null) p.windows.join(pubCache, 'bin'),
    ];
    final seen = <String>{};
    return candidates.where((directory) {
      return _directoryExists(directory) && seen.add(_normalizePath(directory));
    }).toList();
  }

  List<String> missingToolDirectories() {
    final entries = (_variable('PATH') ?? '')
        .split(';')
        .where((entry) => entry.trim().isNotEmpty)
        .map(_normalizePath)
        .toSet();
    return toolDirectories()
        .where((directory) => !entries.contains(_normalizePath(directory)))
        .toList();
  }

  Future<EnvironmentCheck> checkCommand(String command, String label) async {
    try {
      if (isWindows) {
        final lookup = await _runProcess(_systemExecutable('where.exe'), [
          command,
        ], runInShell: false).timeout(const Duration(seconds: 30));
        if (lookup.exitCode != 0 || lookup.stdout.toString().trim().isEmpty) {
          return EnvironmentCheck(label, false, 'Command not found on PATH.');
        }
      }
      final result = await _runProcess(command, [
        '--version',
      ], runInShell: isWindows).timeout(const Duration(seconds: 30));
      if (result.exitCode == 0) return EnvironmentCheck(label, true);
      return EnvironmentCheck(
        label,
        false,
        'Command failed (exit code ${result.exitCode}).',
      );
    } on ProcessException catch (error) {
      return EnvironmentCheck(
        label,
        false,
        'Command could not start: ${error.message}',
      );
    } on TimeoutException {
      return EnvironmentCheck(label, false, 'Version check timed out.');
    }
  }

  Future<bool> isFluffoldInstalled() async {
    for (final directory in toolDirectories()) {
      for (final extension in ['exe', 'bat', 'cmd']) {
        if (_fileExists(p.windows.join(directory, 'fluffold.$extension'))) {
          return true;
        }
      }
    }
    try {
      final result = await _runProcess(_systemExecutable('where.exe'), [
        'fluffold',
      ], runInShell: false).timeout(const Duration(seconds: 30));
      return result.exitCode == 0 && result.stdout.toString().trim().isNotEmpty;
    } on ProcessException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  String _systemExecutable(String name) {
    final windows = _variable('SystemRoot') ?? _variable('WINDIR');
    return windows == null ? name : p.windows.join(windows, 'System32', name);
  }

  /// Returns newly added directories. The script rereads saved PATH at write time.
  Future<List<String>> setupPath() async {
    if (!isWindows) {
      throw const EnvironmentSetupException(
        'PATH setup currently supports Windows only.',
      );
    }
    final directories = toolDirectories();
    if (directories.isEmpty) {
      throw const EnvironmentSetupException(
        'No Dart CLI tool directories found. Install Fluffold first, then run setup-path again.',
      );
    }
    try {
      final result = await _runProcess(
        _systemExecutable(r'WindowsPowerShell\v1.0\powershell.exe'),
        [
          '-NoLogo',
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          _setupPathScript,
        ],
        runInShell: false,
        environment: {'FLUFFOLD_PATH_DIRECTORIES': jsonEncode(directories)},
      );
      if (result.exitCode != 0) {
        throw EnvironmentSetupException(
          'Could not configure user PATH: ${result.stderr.toString().trim()}',
        );
      }
      final decoded = jsonDecode(result.stdout.toString());
      if (decoded is! List || decoded.any((entry) => entry is! String)) {
        throw const FormatException('Expected a list of directories.');
      }
      return List<String>.from(decoded);
    } on ProcessException catch (error) {
      throw EnvironmentSetupException(
        'Could not start PowerShell: ${error.message}',
      );
    } on FormatException {
      throw const EnvironmentSetupException(
        'PowerShell returned an invalid PATH setup response.',
      );
    }
  }

  // Keep paths in an environment variable so they are never interpreted as code.
  // Read the raw registry value to preserve references such as %USERPROFILE%.
  static const _setupPathScript = r'''
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
function Get-UserPath {
    $userKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment')
    $value = ''
    $kind = [Microsoft.Win32.RegistryValueKind]::ExpandString
    if ($null -ne $userKey) {
        try {
            if ($userKey.GetValueNames() -contains 'Path') {
                $value = [string]$userKey.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                $kind = $userKey.GetValueKind('Path')
            }
        } finally {
            $userKey.Dispose()
        }
    }
    return [pscustomobject]@{ Value = $value; Kind = $kind }
}
function Set-UserPath([string]$value, [Microsoft.Win32.RegistryValueKind]$kind) {
    # The .NET environment setter writes REG_SZ. Preserve the existing kind.
    if (-not ('Fluffold.EnvironmentBroadcast' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Fluffold {
    public static class EnvironmentBroadcast {
        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern IntPtr SendMessageTimeout(
            IntPtr window, uint message, UIntPtr parameter, string setting,
            uint flags, uint timeout, out UIntPtr result);
    }
}
'@
    }
    $userKey = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
    try {
        $userKey.SetValue('Path', $value, $kind)
    } finally {
        $userKey.Dispose()
    }
    $result = [UIntPtr]::Zero
    [void][Fluffold.EnvironmentBroadcast]::SendMessageTimeout(
        [IntPtr]0xffff, 0x1a, [UIntPtr]::Zero, 'Environment', 2, 1000, [ref]$result)
}
try {
    $directories = ConvertFrom-Json -InputObject $env:FLUFFOLD_PATH_DIRECTORIES
    $savedPath = Get-UserPath
    $userPath = $savedPath.Value
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    function Normalize-PathEntry([string]$entry) {
        $expanded = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim([char]34)).Replace('/', '\')
        try { $expanded = [IO.Path]::GetFullPath($expanded) } catch { }
        return $expanded.TrimEnd([char]92)
    }
    $known = @{}
    foreach ($entry in (($userPath + ';' + $machinePath) -split ';')) {
        if (-not [string]::IsNullOrWhiteSpace($entry)) {
            $known[(Normalize-PathEntry $entry)] = $true
        }
    }
    $added = [System.Collections.Generic.List[string]]::new()
    foreach ($directory in $directories) {
        if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
            throw "Tool directory no longer exists: $directory"
        }
        $normalized = Normalize-PathEntry $directory
        if (-not $known.ContainsKey($normalized)) {
            if ($userPath.Length -gt 0 -and -not $userPath.EndsWith(';')) {
                $userPath += ';'
            }
            $userPath += $directory
            $known[$normalized] = $true
            $added.Add($directory)
        }
    }
    if ($added.Count -gt 0) {
        Set-UserPath $userPath $savedPath.Kind
    }
    ConvertTo-Json -InputObject @($added.ToArray()) -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
''';
}
