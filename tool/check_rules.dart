import 'dart:io';

/// Checks the team rules from AGENTS.md that a machine can verify.
///
/// Usage:
///   dart run tool/check_rules.dart              # every file in lib/ and test/
///   dart run tool/check_rules.dart a.dart b.dart  # only the given files
///
/// Exits with code 1 when any rule is broken. Used by the pre-commit hook and
/// by CI, so every developer and every AI agent is held to the same rules.
void main(List<String> args) {
  final packageName = _readPackageName();
  final files = args.isEmpty
      ? _collectDartFiles(['lib', 'test'])
      : args.map(_normalize).where(_isCheckedPath).toList();

  final violations = <Violation>[];
  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final source = file.readAsStringSync();
    if (_isGenerated(path, source)) continue;
    violations.addAll(checkFile(path, source, packageName));
  }

  if (violations.isEmpty) {
    stdout.writeln('check_rules: ${files.length} files, no violations.');
    return;
  }
  for (final v in violations) {
    stderr.writeln(v);
  }
  stderr
    ..writeln()
    ..writeln(
      'check_rules: ${violations.length} violations. '
      'See AGENTS.md and .agents/skills/ for the rules.',
    );
  exitCode = 1;
}

class Violation {
  Violation(this.path, this.line, this.rule, this.message);

  final String path;
  final int line;
  final String rule;
  final String message;

  @override
  String toString() => '$path:$line: [$rule] $message';
}

class SourceLine {
  SourceLine(this.number, this.raw, this.code, this.comment);

  final int number;
  final String raw;

  /// The line with string contents blanked out and comments removed, so code
  /// patterns never match text that only appears inside a string or comment.
  final String code;
  final String comment;
}

List<Violation> checkFile(String path, String source, String packageName) {
  final lines = splitCodeAndComments(source);
  final out = <Violation>[];
  void add(SourceLine l, String rule, String message) =>
      out.add(Violation(path, l.number, rule, message));

  final inLib = path.startsWith('lib/');
  final inTest = path.startsWith('test/');
  final isLogger = path == 'lib/core/utils/app_logger.dart';
  final isTheme = path.startsWith('lib/core/theme/');
  final location = _FeatureLocation.of(path);

  for (var i = 0; i < lines.length; i++) {
    final l = lines[i];
    final code = l.code;
    final previousComment = i > 0 ? lines[i - 1].comment : '';

    if (_printCall.hasMatch(code)) {
      add(l, 'no-print', 'print()/debugPrint() is forbidden, use AppLogger.');
    }
    if (!isLogger && _developerImport.hasMatch(l.raw)) {
      add(l, 'no-print', 'dart:developer is only allowed in AppLogger.');
    }
    if (_debugLog.hasMatch(code) &&
        !l.comment.contains('log-keep:') &&
        !previousComment.contains('log-keep:')) {
      add(
        l,
        'temp-log',
        'AppLogger.d is a temporary log: remove it, or add "// log-keep: <reason + deadline>".',
      );
    }
    if (isLogger && _nonEmptyEnabledTags.hasMatch(code)) {
      add(l, 'temp-log', 'AppLogger.enabledTags must be empty when committed.');
    }

    if (location != null &&
        (location.layer == 'data' || location.layer == 'repository') &&
        _tryCatch.hasMatch(code)) {
      add(
        l,
        'no-catch',
        'try/catch is forbidden in data/ and repository/, let errors reach the controller.',
      );
    }
    if (inLib &&
        _resolveCall.hasMatch(code) &&
        !l.comment.contains('token-retry:') &&
        !previousComment.contains('token-retry:')) {
      add(
        l,
        'no-fake-success',
        'handler.resolve turns an error into a fake success; only allowed for the token-refresh retry, marked "// token-retry: <reason>".',
      );
    }

    if (_legacyStateManagement.hasMatch(code)) {
      add(
        l,
        'state',
        'Only Riverpod codegen (@riverpod) is allowed for state management.',
      );
    }

    if (inLib && !isTheme && _hardcodedStyle.hasMatch(code)) {
      add(l, 'theme', 'TextStyle(...) outside core/theme, use AppTextStyles.');
    }

    final importTarget = _importTarget(l.raw);

    if (inLib && !isTheme) {
      final colorProblem = _colorChecks
          .where((check) => check.$1.hasMatch(code))
          .map((check) => check.$2)
          .followedBy([
            if (importTarget != null &&
                importTarget.endsWith('app_palette.dart'))
              'importing app_palette.dart',
          ])
          .firstOrNull;
      if (colorProblem != null) {
        add(
          l,
          'color',
          '$colorProblem outside core/theme; use a role from context.colors, and add a new role to AppColors when the design needs one.',
        );
      }
    }
    if (importTarget != null) {
      final problem = checkImport(path, importTarget, packageName);
      if (problem != null) add(l, 'import', problem);
    }

    if (l.comment.isNotEmpty) {
      if (_fixme.hasMatch(l.comment)) {
        add(
          l,
          'comment',
          'FIXME is forbidden, use TODO(owner): ... - TICKET-123.',
        );
      }
      if (_todo.hasMatch(l.comment) && !_validTodo.hasMatch(l.comment)) {
        add(
          l,
          'comment',
          'TODO needs an owner and a ticket: // TODO(name): what - TTL-1234.',
        );
      }
      if (_nonEnglish.hasMatch(_withoutDoubleQuoted(l.comment))) {
        add(
          l,
          'comment',
          'Comments must be in English; quote other-language text verbatim in "double quotes".',
        );
      }
    }

    if (inTest) {
      final description = _testDescription.firstMatch(l.raw);
      final text = description?.group(2) ?? description?.group(3) ?? '';
      if (_nonEnglish.hasMatch(_withoutDoubleQuoted(text))) {
        add(
          l,
          'test-english',
          'test()/group() descriptions must be in English; quote server text verbatim in "double quotes".',
        );
      }
    }
  }
  return out;
}

/// Returns why [importPath] must not be imported from [fromPath], or null.
String? checkImport(String fromPath, String importPath, String packageName) {
  if (_forbiddenPackages.any(importPath.startsWith)) {
    return 'Forbidden state-management package: $importPath.';
  }
  if (importPath == 'package:flutter_riverpod/legacy.dart' ||
      importPath == 'package:riverpod/legacy.dart') {
    return 'Legacy Riverpod providers are forbidden, use @riverpod codegen.';
  }

  final target = _resolveImport(fromPath, importPath, packageName);
  if (target == null) return null;
  final from = _FeatureLocation.of(fromPath);
  final to = _FeatureLocation.of(target);

  if (fromPath.startsWith('lib/core/') &&
      !fromPath.startsWith('lib/core/router/') &&
      to != null) {
    return 'core/ must not depend on a feature ($target).';
  }
  if (from == null || to == null) return null;

  if (from.feature != to.feature) {
    return 'Cross-feature import ($target): move shared code to core/.';
  }
  const allowed = {
    'data': {'data'},
    'repository': {'data', 'repository'},
    'presentation': {'data', 'repository', 'presentation'},
  };
  final allowedLayers = allowed[from.layer];
  if (allowedLayers != null && !allowedLayers.contains(to.layer)) {
    return '${from.layer}/ must not import ${to.layer}/ (data <- repository <- presentation).';
  }
  final isWidget = from.layer == 'presentation' && !from.isController;
  final isApiFile = to.layer == 'data' && target.endsWith('_api.dart');
  if (isWidget && (to.layer == 'repository' || isApiFile)) {
    return 'Widgets must go through a controller, not import $target.';
  }
  return null;
}

class _FeatureLocation {
  _FeatureLocation(this.feature, this.layer, this.isController);

  final String feature;
  final String layer;
  final bool isController;

  static _FeatureLocation? of(String path) {
    final m = RegExp(r'^lib/features/([^/]+)/([^/]+)(/.*)?$').firstMatch(path);
    if (m == null) return null;
    final rest = m.group(3) ?? '';
    return _FeatureLocation(
      m.group(1)!,
      m.group(2)!,
      rest.startsWith('/controller/'),
    );
  }
}

String? _resolveImport(String fromPath, String importPath, String packageName) {
  final packagePrefix = 'package:$packageName/';
  if (importPath.startsWith(packagePrefix)) {
    return 'lib/${importPath.substring(packagePrefix.length)}';
  }
  if (importPath.contains(':')) return null;
  final segments = fromPath.split('/')..removeLast();
  for (final part in importPath.split('/')) {
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else if (part != '.') {
      segments.add(part);
    }
  }
  return segments.join('/');
}

String? _importTarget(String rawLine) {
  final match = _importDirective.firstMatch(rawLine);
  return match?.group(2) ?? match?.group(3);
}

/// Splits Dart source into per-line code and comment parts. String contents
/// are replaced by spaces (quotes kept) so that patterns only match real code.
List<SourceLine> splitCodeAndComments(String source) {
  final rawLines = source.split('\n');
  final result = <SourceLine>[];

  var inBlockComment = false;
  String? openString;
  var rawString = false;

  for (var n = 0; n < rawLines.length; n++) {
    final line = rawLines[n];
    final code = StringBuffer();
    final comment = StringBuffer();
    var i = 0;

    if (openString != null && openString.length == 1) {
      openString = null;
    }

    while (i < line.length) {
      final c = line[i];
      final rest = line.substring(i);

      if (inBlockComment) {
        if (rest.startsWith('*/')) {
          inBlockComment = false;
          i += 2;
        } else {
          comment.write(c);
          i++;
        }
        continue;
      }

      if (openString != null) {
        if (!rawString && c == r'\') {
          code.write('  ');
          i += 2;
          continue;
        }
        if (rest.startsWith(openString)) {
          code.write(openString);
          i += openString.length;
          openString = null;
          continue;
        }
        code.write(' ');
        i++;
        continue;
      }

      if (rest.startsWith('//')) {
        comment.write(line.substring(i + 2));
        break;
      }
      if (rest.startsWith('/*')) {
        inBlockComment = true;
        i += 2;
        continue;
      }
      if (c == '"' || c == "'") {
        rawString = i > 0 && line[i - 1] == 'r';
        final triple = c * 3;
        openString = rest.startsWith(triple) ? triple : c;
        code.write(openString);
        i += openString.length;
        continue;
      }
      code.write(c);
      i++;
    }

    result.add(SourceLine(n + 1, line, code.toString(), comment.toString()));
  }
  return result;
}

String _withoutDoubleQuoted(String text) =>
    text.replaceAll(RegExp(r'"[^"]*"'), '');

bool _isGenerated(String path, String source) =>
    _generatedSuffixes.any(path.endsWith) ||
    source.contains('GENERATED CODE - DO NOT MODIFY');

bool _isCheckedPath(String path) =>
    path.endsWith('.dart') &&
    (path.startsWith('lib/') || path.startsWith('test/'));

String _normalize(String path) =>
    path.replaceAll(r'\', '/').replaceFirst(RegExp(r'^\./'), '');

List<String> _collectDartFiles(List<String> roots) => [
  for (final root in roots)
    if (Directory(root).existsSync())
      for (final entity in Directory(root).listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          _normalize(entity.path),
]..sort();

String _readPackageName() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stderr.writeln('check_rules: run this from the project root.');
    exit(2);
  }
  final match = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  return match?.group(1) ?? '';
}

const _generatedSuffixes = [
  '.g.dart',
  '.freezed.dart',
  '.gr.dart',
  '.mocks.dart',
  '.config.dart',
];

const _forbiddenPackages = [
  'package:provider/',
  'package:flutter_bloc/',
  'package:bloc/',
  'package:get/',
  'package:mobx/',
  'package:flutter_mobx/',
];

final _printCall = RegExp(r'(^|[^\w.$])(print|debugPrint)\s*\(');
final _developerImport = RegExp(r'''import\s+['"]dart:developer['"]''');
final _debugLog = RegExp(r'\bAppLogger\s*\.\s*d\s*\(');
final _nonEmptyEnabledTags = RegExp(
  r'enabledTags\s*=\s*(const\s*)?(<[^>]*>\s*)?\{\s*[^}\s]',
);
final _tryCatch = RegExp(r'(^|[^\w$])(try\s*\{|catch\s*\(|catchError\s*\()');
final _resolveCall = RegExp(r'\bhandler\s*\.\s*resolve\s*\(');
final _legacyStateManagement = RegExp(
  r'(^|[^\w$])(StateNotifierProvider|ChangeNotifierProvider|StateProvider|StateNotifier)\b',
);
final _hardcodedStyle = RegExp(r'(^|[^\w$])TextStyle\s*\(');
final _colorChecks = <(RegExp, String)>[
  (
    RegExp(r'(^|[^\w$])Color\s*(\.\s*\w+\s*)?\('),
    'Color(...) / Color.xxx(...)',
  ),
  (RegExp(r'(^|[^\w$])Colors\s*\.\s*(?!transparent\b)\w'), 'Colors.xxx'),
  (RegExp(r'(^|[^\w$])CupertinoColors\s*\.'), 'CupertinoColors.xxx'),
  (
    RegExp(r'\.\s*(withOpacity|withValues|withAlpha)\s*\('),
    '.withOpacity / .withValues / .withAlpha',
  ),
  (RegExp(r'\.\s*colorScheme\b'), '.colorScheme'),
];
final _importDirective = RegExp(
  r'''^\s*(import|export)\s+(?:'([^']+)'|"([^"]+)")''',
);
final _fixme = RegExp(r'\bFIXME\b');
final _todo = RegExp(r'\bTODO\b');
final _validTodo = RegExp(r'\bTODO\([^)\s]+\):.*\b[A-Z][A-Z0-9]+-\d+\b');
final _nonEnglish = RegExp('[À-ɏḀ-ỿ぀-ヿ㐀-鿿ｦ-ﾟ]');
final _testDescription = RegExp(
  r'''\b(test|group|testWidgets)\(\s*'([^']*)'|\b(?:test|group|testWidgets)\(\s*"([^"]*)"''',
);
