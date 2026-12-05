import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_calculator/main.dart';

void main() {
  Future<void> tapSequence(WidgetTester tester, List<String> keys) async {
    for (final key in keys) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
  }

  testWidgets('displays only addition and subtraction operators', (tester) async {
    await tester.pumpWidget(const TimeCalculatorApp());

    expect(find.byKey(const Key('key_add')), findsOneWidget);
    expect(find.byKey(const Key('key_subtract')), findsOneWidget);
    expect(find.text('×'), findsNothing);
    expect(find.text('÷'), findsNothing);
    expect(find.text('*'), findsNothing);
    expect(find.text('/'), findsNothing);
  });

  testWidgets('performs HH:MM addition via keypad taps', (tester) async {
    await tester.pumpWidget(const TimeCalculatorApp());

    await tapSequence(tester, [
      'key_0',
      'key_8',
      'key_3',
      'key_0',
      'key_add',
      'key_0',
      'key_1',
      'key_4',
      'key_5',
      'key_equals',
    ]);

    expect(
      tester.widget<Text>(find.byKey(const Key('main_display'))).data,
      '10:15',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('expression_display'))).data,
      '08:30 + 01:45 =',
    );
  });

  testWidgets('performs subtraction producing negative time', (tester) async {
    await tester.pumpWidget(const TimeCalculatorApp());

    await tapSequence(tester, [
      'key_0',
      'key_1',
      'key_0',
      'key_0',
      'key_subtract',
      'key_0',
      'key_2',
      'key_3',
      'key_0',
      'key_equals',
    ]);

    expect(
      tester.widget<Text>(find.byKey(const Key('main_display'))).data,
      '-01:30',
    );
  });

  testWidgets('shows error message when entering invalid minutes >= 60', (
    tester,
  ) async {
    await tester.pumpWidget(const TimeCalculatorApp());

    await tapSequence(tester, ['key_0', 'key_8', 'key_7']);

    expect(
      tester.widget<Text>(find.byKey(const Key('status_display'))).data,
      'Os minutos devem estar entre 00 e 59',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('main_display'))).data,
      '08',
    );
  });

  testWidgets('opens history bottom sheet and displays recorded calculation', (
    tester,
  ) async {
    await tester.pumpWidget(const TimeCalculatorApp());

    await tapSequence(tester, [
      'key_0',
      'key_8',
      'key_3',
      'key_0',
      'key_add',
      'key_0',
      'key_1',
      'key_4',
      'key_5',
      'key_equals',
    ]);

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();

    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('08:30 + 01:45'), findsOneWidget);
    expect(find.text('10:15'), findsWidgets);
  });

  testWidgets('display panel is taller than compact keypad on portrait phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TimeCalculatorApp());

    final displaySize = tester.getSize(find.byKey(const Key('display_panel')));
    final keypadSize = tester.getSize(find.byKey(const Key('keypad_panel')));
    final key5Size = tester.getSize(find.byKey(const Key('key_5')));

    expect(displaySize.height, greaterThan(keypadSize.height));
    expect(key5Size.height, lessThanOrEqualTo(key5Size.width));
  });
}
