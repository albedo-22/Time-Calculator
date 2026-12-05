/// Operações suportadas pela calculadora de tempo.
enum TimeOperator {
  add,
  subtract;

  String get symbol => switch (this) {
        TimeOperator.add => '+',
        TimeOperator.subtract => '−',
      };
}

/// Entrada registrada no histórico de cálculos.
class CalculationHistoryEntry {
  const CalculationHistoryEntry({
    required this.expression,
    required this.result,
    required this.resultMinutes,
  });

  final String expression;
  final String result;
  final int resultMinutes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculationHistoryEntry &&
          runtimeType == other.runtimeType &&
          expression == other.expression &&
          result == other.result &&
          resultMinutes == other.resultMinutes;

  @override
  int get hashCode => Object.hash(expression, result, resultMinutes);
}

/// Formata um total de minutos no formato `HH:MM` (com sinal `-` quando negativo).
String formatMinutes(int totalMinutes) {
  final isNegative = totalMinutes < 0;
  final absMinutes = totalMinutes.abs();
  final hours = absMinutes ~/ 60;
  final minutes = absMinutes % 60;
  final formatted =
      '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  return isNegative ? '-$formatted' : formatted;
}

/// Formata um total de minutos em forma legível, como `6h 45min` ou `-1h 30min`.
String formatHumanReadable(int totalMinutes) {
  final isNegative = totalMinutes < 0;
  final absMinutes = totalMinutes.abs();
  final hours = absMinutes ~/ 60;
  final minutes = absMinutes % 60;
  final formatted = '${hours}h ${minutes.toString().padLeft(2, '0')}min';
  return isNegative ? '-$formatted' : formatted;
}

/// Converte uma string de entrada (`HH:MM`, `H:MM`, `HH:` ou `HH`) para minutos.
///
/// Retorna `null` se o formato estiver incompleto (ex.: `08:3`) ou inválido
/// (ex.: minutos >= 60 ou caracteres não numéricos).
int? parseTimeInput(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final digitRegex = RegExp(r'^\d+$');

  if (trimmed.contains(':')) {
    final parts = trimmed.split(':');
    if (parts.length != 2) {
      return null;
    }

    final hoursPart = parts[0];
    final minutesPart = parts[1];

    if (hoursPart.isEmpty || !digitRegex.hasMatch(hoursPart)) {
      return null;
    }

    final hours = int.tryParse(hoursPart);
    if (hours == null) {
      return null;
    }

    if (minutesPart.isEmpty) {
      return hours * 60;
    }

    if (minutesPart.length != 2 || !digitRegex.hasMatch(minutesPart)) {
      return null;
    }

    final minutes = int.tryParse(minutesPart);
    if (minutes == null || minutes < 0 || minutes > 59) {
      return null;
    }

    return hours * 60 + minutes;
  }

  if (!digitRegex.hasMatch(trimmed)) {
    return null;
  }

  final hours = int.tryParse(trimmed);
  if (hours == null) {
    return null;
  }

  return hours * 60;
}

/// Estado imutável da calculadora de tempo.
class TimeCalculatorState {
  const TimeCalculatorState({
    this.currentInput = '',
    this.accumulatorMinutes,
    this.pendingOperator,
    this.expressionText = '',
    this.hasEvaluatedResult = false,
    this.errorMessage,
    this.history = const [],
  });

  final String currentInput;
  final int? accumulatorMinutes;
  final TimeOperator? pendingOperator;
  final String expressionText;
  final bool hasEvaluatedResult;
  final String? errorMessage;
  final List<CalculationHistoryEntry> history;

  String get displayText {
    if (currentInput.isNotEmpty) {
      return currentInput;
    }
    if (hasEvaluatedResult && accumulatorMinutes != null) {
      return formatMinutes(accumulatorMinutes!);
    }
    return '00:00';
  }

  bool get isPlaceholder => currentInput.isEmpty && !hasEvaluatedResult;

  String? get readableSubtitle {
    if (hasEvaluatedResult && accumulatorMinutes != null) {
      return formatHumanReadable(accumulatorMinutes!);
    }
    return null;
  }

  TimeCalculatorState copyWith({
    String? currentInput,
    int? accumulatorMinutes,
    bool clearAccumulator = false,
    TimeOperator? pendingOperator,
    bool clearPendingOperator = false,
    String? expressionText,
    bool? hasEvaluatedResult,
    String? errorMessage,
    bool clearErrorMessage = false,
    List<CalculationHistoryEntry>? history,
  }) {
    return TimeCalculatorState(
      currentInput: currentInput ?? this.currentInput,
      accumulatorMinutes: clearAccumulator
          ? null
          : (accumulatorMinutes ?? this.accumulatorMinutes),
      pendingOperator: clearPendingOperator
          ? null
          : (pendingOperator ?? this.pendingOperator),
      expressionText: expressionText ?? this.expressionText,
      hasEvaluatedResult: hasEvaluatedResult ?? this.hasEvaluatedResult,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      history: history ?? this.history,
    );
  }
}

/// Controlador puro das transições de estado da calculadora de tempo.
class TimeCalculatorController {
  TimeCalculatorController({TimeCalculatorState? initialState})
      : _state = initialState ?? const TimeCalculatorState();

  static const int maxHistoryEntries = 30;
  static const String _invalidMinuteError =
      'Os minutos devem estar entre 00 e 59';
  static const String _incompleteMinutesError =
      'Complete os minutos no formato HH:MM';
  static const String _missingSecondOperandError =
      'Informe o segundo horário (HH:MM)';

  TimeCalculatorState _state;

  TimeCalculatorState get state => _state;

  void inputDigit(String digit) {
    if (digit.length != 1 || !RegExp(r'^\d$').hasMatch(digit)) {
      return;
    }

    var workingState = _state.copyWith(clearErrorMessage: true);

    if (workingState.hasEvaluatedResult &&
        workingState.pendingOperator == null) {
      workingState = workingState.copyWith(
        currentInput: '',
        clearAccumulator: true,
        expressionText: '',
        hasEvaluatedResult: false,
      );
    }

    final current = workingState.currentInput;

    if (current.contains(':')) {
      final parts = current.split(':');
      final minutesPart = parts.length > 1 ? parts[1] : '';
      if (minutesPart.length >= 2) {
        _state = workingState;
        return;
      }
      if (minutesPart.isEmpty && int.parse(digit) > 5) {
        _state = workingState.copyWith(errorMessage: _invalidMinuteError);
        return;
      }
      _state = workingState.copyWith(currentInput: '$current$digit');
      return;
    }

    if (current.length < 2) {
      _state = workingState.copyWith(currentInput: '$current$digit');
      return;
    }

    if (current.length == 2) {
      if (int.parse(digit) > 5) {
        _state = workingState.copyWith(errorMessage: _invalidMinuteError);
        return;
      }
      _state = workingState.copyWith(currentInput: '$current:$digit');
      return;
    }

    _state = workingState;
  }

  void inputColon() {
    var workingState = _state.copyWith(clearErrorMessage: true);

    if (workingState.hasEvaluatedResult &&
        workingState.pendingOperator == null) {
      _state = workingState.copyWith(
        currentInput: '00:',
        clearAccumulator: true,
        expressionText: '',
        hasEvaluatedResult: false,
      );
      return;
    }

    final current = workingState.currentInput;
    if (current.contains(':')) {
      _state = workingState;
      return;
    }

    if (current.isEmpty) {
      _state = workingState.copyWith(currentInput: '00:');
      return;
    }

    final paddedHours = current.length == 1 ? '0$current' : current;
    _state = workingState.copyWith(currentInput: '$paddedHours:');
  }

  void backspace() {
    final workingState = _state.copyWith(clearErrorMessage: true);
    if (workingState.currentInput.isNotEmpty) {
      final trimmed = workingState.currentInput
          .substring(0, workingState.currentInput.length - 1);
      _state = workingState.copyWith(currentInput: trimmed);
      return;
    }

    if (workingState.hasEvaluatedResult &&
        workingState.pendingOperator == null) {
      _state = TimeCalculatorState(history: workingState.history);
      return;
    }

    _state = workingState;
  }

  void clear() {
    _state = TimeCalculatorState(history: _state.history);
  }

  void clearHistory() {
    _state = _state.copyWith(history: const []);
  }

  void selectOperator(TimeOperator op) {
    final workingState = _state.copyWith(clearErrorMessage: true);
    final current = workingState.currentInput;

    if (current.isEmpty) {
      final baseMinutes = workingState.accumulatorMinutes ?? 0;
      _state = workingState.copyWith(
        accumulatorMinutes: baseMinutes,
        pendingOperator: op,
        expressionText: '${formatMinutes(baseMinutes)} ${op.symbol}',
        hasEvaluatedResult: false,
      );
      return;
    }

    final parsed = parseTimeInput(current);
    if (parsed == null) {
      _state = workingState.copyWith(errorMessage: _incompleteMinutesError);
      return;
    }

    if (workingState.accumulatorMinutes != null &&
        workingState.pendingOperator != null) {
      final newTotal = _applyOperator(
        workingState.accumulatorMinutes!,
        parsed,
        workingState.pendingOperator!,
      );
      _state = workingState.copyWith(
        accumulatorMinutes: newTotal,
        pendingOperator: op,
        expressionText: '${formatMinutes(newTotal)} ${op.symbol}',
        currentInput: '',
        hasEvaluatedResult: false,
      );
      return;
    }

    _state = workingState.copyWith(
      accumulatorMinutes: parsed,
      pendingOperator: op,
      expressionText: '${formatMinutes(parsed)} ${op.symbol}',
      currentInput: '',
      hasEvaluatedResult: false,
    );
  }

  void evaluate() {
    final workingState = _state.copyWith(clearErrorMessage: true);
    final pendingOp = workingState.pendingOperator;
    final current = workingState.currentInput;

    if (pendingOp == null) {
      if (current.isNotEmpty) {
        final parsed = parseTimeInput(current);
        if (parsed == null) {
          _state = workingState.copyWith(errorMessage: _incompleteMinutesError);
          return;
        }
        _state = workingState.copyWith(
          accumulatorMinutes: parsed,
          currentInput: '',
          expressionText: '',
          hasEvaluatedResult: true,
        );
        return;
      }
      _state = workingState;
      return;
    }

    if (current.isEmpty) {
      _state = workingState.copyWith(errorMessage: _missingSecondOperandError);
      return;
    }

    final parsed = parseTimeInput(current);
    if (parsed == null) {
      _state = workingState.copyWith(errorMessage: _incompleteMinutesError);
      return;
    }

    final left = workingState.accumulatorMinutes ?? 0;
    final result = _applyOperator(left, parsed, pendingOp);
    final expr =
        '${formatMinutes(left)} ${pendingOp.symbol} ${formatMinutes(parsed)}';
    final formattedResult = formatMinutes(result);

    final updatedHistory = <CalculationHistoryEntry>[
      CalculationHistoryEntry(
        expression: expr,
        result: formattedResult,
        resultMinutes: result,
      ),
      ...workingState.history,
    ].take(maxHistoryEntries).toList(growable: false);

    _state = workingState.copyWith(
      expressionText: '$expr =',
      accumulatorMinutes: result,
      clearPendingOperator: true,
      currentInput: '',
      hasEvaluatedResult: true,
      history: updatedHistory,
    );
  }

  int _applyOperator(int left, int right, TimeOperator op) {
    return switch (op) {
      TimeOperator.add => left + right,
      TimeOperator.subtract => left - right,
    };
  }
}
