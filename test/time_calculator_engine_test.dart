import 'package:flutter_test/flutter_test.dart';
import 'package:time_calculator/src/time_calculator_engine.dart';

void main() {
  group('Formatting and parsing helpers', () {
    test('formatMinutes formats zero, positive, >24h, and negative values', () {
      expect(formatMinutes(0), '00:00');
      expect(formatMinutes(525), '08:45');
      expect(formatMinutes(1575), '26:15');
      expect(formatMinutes(6605), '110:05');
      expect(formatMinutes(-90), '-01:30');
    });

    test('formatHumanReadable formats positive, zero, and negative values', () {
      expect(formatHumanReadable(405), '6h 45min');
      expect(formatHumanReadable(-90), '-1h 30min');
      expect(formatHumanReadable(0), '0h 00min');
    });

    test('parseTimeInput parses valid inputs and rejects invalid/incomplete ones', () {
      expect(parseTimeInput('08:30'), 510);
      expect(parseTimeInput('8:30'), 510);
      expect(parseTimeInput('08:'), 480);
      expect(parseTimeInput('08'), 480);
      expect(parseTimeInput('8'), 480);
      expect(parseTimeInput('08:3'), isNull);
      expect(parseTimeInput('08:60'), isNull);
      expect(parseTimeInput('08:ab'), isNull);
      expect(parseTimeInput(''), isNull);
    });
  });

  group('TimeCalculatorController', () {
    late TimeCalculatorController controller;

    setUp(() {
      controller = TimeCalculatorController();
    });

    void enterDigits(String sequence) {
      for (final ch in sequence.split('')) {
        if (ch == ':') {
          controller.inputColon();
        } else {
          controller.inputDigit(ch);
        }
      }
    }

    test('performs addition including cumulative hours beyond 24h', () {
      enterDigits('0830');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0145');
      controller.evaluate();

      expect(controller.state.displayText, '10:15');
      expect(controller.state.expressionText, '08:30 + 01:45 =');
      expect(controller.state.readableSubtitle, '10h 15min');

      controller.clear();
      enterDigits('2350');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0020');
      controller.evaluate();

      expect(controller.state.displayText, '24:10');
    });

    test('performs subtraction including negative and zero results', () {
      enterDigits('0830');
      controller.selectOperator(TimeOperator.subtract);
      enterDigits('0145');
      controller.evaluate();
      expect(controller.state.displayText, '06:45');

      controller.clear();
      enterDigits('0100');
      controller.selectOperator(TimeOperator.subtract);
      enterDigits('0230');
      controller.evaluate();
      expect(controller.state.displayText, '-01:30');
      expect(controller.state.readableSubtitle, '-1h 30min');

      controller.clear();
      enterDigits('0500');
      controller.selectOperator(TimeOperator.subtract);
      enterDigits('0500');
      controller.evaluate();
      expect(controller.state.displayText, '00:00');
    });

    test('supports auto-colon, explicit colon, leading colon, and hours-only', () {
      enterDigits('0830');
      expect(controller.state.displayText, '08:30');

      controller.clear();
      enterDigits('8:30');
      expect(controller.state.displayText, '08:30');

      controller.clear();
      enterDigits(':45');
      expect(controller.state.displayText, '00:45');

      controller.clear();
      enterDigits('2');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0030');
      controller.evaluate();
      expect(controller.state.displayText, '02:30');
    });

    test('rejects invalid first minute digit and incomplete minutes', () {
      enterDigits('087');
      expect(controller.state.displayText, '08');
      expect(
        controller.state.errorMessage,
        'Os minutos devem estar entre 00 e 59',
      );

      controller.clear();
      enterDigits('083');
      expect(controller.state.displayText, '08:3');

      controller.selectOperator(TimeOperator.add);
      expect(
        controller.state.errorMessage,
        'Complete os minutos no formato HH:MM',
      );

      controller.evaluate();
      expect(
        controller.state.errorMessage,
        'Complete os minutos no formato HH:MM',
      );
    });

    test('chains operations and switches pending operator cleanly', () {
      enterDigits('0800');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0130');
      controller.selectOperator(TimeOperator.subtract);
      expect(controller.state.expressionText, '09:30 −');

      enterDigits('0045');
      controller.evaluate();
      expect(controller.state.displayText, '08:45');

      controller.clear();
      enterDigits('0800');
      controller.selectOperator(TimeOperator.add);
      controller.selectOperator(TimeOperator.subtract);
      expect(controller.state.pendingOperator, TimeOperator.subtract);
      expect(controller.state.expressionText, '08:00 −');
    });

    test('continues from evaluated result on operator or starts fresh on digit', () {
      enterDigits('1000');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0015');
      controller.evaluate();
      expect(controller.state.displayText, '10:15');

      controller.selectOperator(TimeOperator.add);
      enterDigits('0015');
      controller.evaluate();
      expect(controller.state.displayText, '10:30');

      enterDigits('0100');
      expect(controller.state.displayText, '01:00');
      expect(controller.state.expressionText, '');
    });

    test('handles backspace, clear, and records calculation history', () {
      enterDigits('0830');
      controller.backspace();
      expect(controller.state.displayText, '08:3');

      controller.backspace();
      expect(controller.state.displayText, '08:');

      controller.inputDigit('4');
      controller.inputDigit('5');
      controller.selectOperator(TimeOperator.add);
      enterDigits('0015');
      controller.evaluate();

      expect(controller.state.history.length, 1);
      expect(controller.state.history.first.expression, '08:45 + 00:15');
      expect(controller.state.history.first.result, '09:00');

      controller.clear();
      expect(controller.state.displayText, '00:00');
      expect(controller.state.isPlaceholder, isTrue);
      expect(controller.state.history.length, 1);

      controller.clearHistory();
      expect(controller.state.history, isEmpty);
    });
  });
}
