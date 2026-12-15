import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_rules.dart';

const widgetPath = 'lib/features/order/presentation/widgets/order_tile.dart';
const themePath = 'lib/core/theme/app_colors.dart';

List<int> colorViolations(String path, String source) => checkFile(
  path,
  source,
  'tllab_mobile_app_flutter',
).where((v) => v.rule == 'color').map((v) => v.line).toList();

void main() {
  group('R1 - colors are created only in core/theme', () {
    test('reports a hex Color outside core/theme', () {
      expect(colorViolations(widgetPath, 'const c = Color(0xFF112233);'), [1]);
    });

    test('reports Color.fromARGB, Color.fromRGBO and Color.lerp', () {
      const source = '''
final a = Color.fromARGB(255, 1, 2, 3);
final b = Color.fromRGBO(1, 2, 3, 1);
final c = Color.lerp(x, y, 0.5);
''';

      expect(colorViolations(widgetPath, source), [1, 2, 3]);
    });

    test('reports Colors and CupertinoColors constants', () {
      const source = '''
final a = Colors.white;
final b = Colors.red.shade100;
final c = CupertinoColors.systemBlue;
''';

      expect(colorViolations(widgetPath, source), [1, 2, 3]);
    });

    test('reports colors used through an import prefix', () {
      const source = '''
final a = ui.Color(0xFF112233);
final b = m.Colors.red;
final c = cupertino.CupertinoColors.white;
''';

      expect(colorViolations(widgetPath, source), [1, 2, 3]);
    });

    test('allows Colors.transparent', () {
      expect(colorViolations(widgetPath, 'color: Colors.transparent,'), []);
    });

    test('allows creating colors inside core/theme', () {
      const source = '''
static const brand = Color(0xFF6F3CC8);
final c = Color.lerp(a, b, t);
''';

      expect(colorViolations(themePath, source), []);
    });

    test('ignores color code inside strings and comments', () {
      const source = '''
// Never write Colors.white or Color(0xFF000000) here.
const hint = 'Colors.white';
''';

      expect(colorViolations(widgetPath, source), []);
    });

    test('does not report names that only contain Color', () {
      const source = '''
final c = context.colors.primary;
final d = AppColors.light.surface;
Widget build() => Container(color: backgroundColor);
''';

      expect(colorViolations(widgetPath, source), []);
    });
  });

  group('R2 - the palette is private to core/theme', () {
    test('reports an import of app_palette.dart outside core/theme', () {
      const source = '''
import 'package:tllab_mobile_app_flutter/core/theme/app_palette.dart';
import '../../../../core/theme/app_palette.dart';
''';

      expect(colorViolations(widgetPath, source), [1, 2]);
    });

    test('allows importing app_palette.dart inside core/theme', () {
      expect(colorViolations(themePath, "import 'app_palette.dart';"), []);
    });
  });

  group('R3 - widgets read colors only through context.colors', () {
    test('reports colorScheme access outside core/theme', () {
      const source = '''
final a = Theme.of(context).colorScheme.primary;
final b = theme.colorScheme;
''';

      expect(colorViolations(widgetPath, source), [1, 2]);
    });
  });

  group('R4 - translucent colors are declared as roles', () {
    test(
      'reports withOpacity, withValues and withAlpha outside core/theme',
      () {
        const source = '''
final a = context.colors.primary.withOpacity(0.5);
final b = context.colors.primary.withValues(alpha: 0.5);
final c = context.colors.primary.withAlpha(128);
''';

        expect(colorViolations(widgetPath, source), [1, 2, 3]);
      },
    );
  });

  group('R5 - tests are not checked for colors', () {
    test('does not report colors in test files', () {
      const source = '''
final a = Colors.white;
final b = Color(0xFF112233);
''';

      expect(colorViolations('test/core/theme/a_test.dart', source), []);
    });
  });
}
