import 'package:material_ui/material_ui.dart';

import 'time_calculator_engine.dart';

class TimeCalculatorScreen extends StatefulWidget {
  const TimeCalculatorScreen({super.key});

  @override
  State<TimeCalculatorScreen> createState() => _TimeCalculatorScreenState();
}

class _TimeCalculatorScreenState extends State<TimeCalculatorScreen> {
  final TimeCalculatorController _controller = TimeCalculatorController();

  void _apply(VoidCallback action) {
    setState(action);
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final history = _controller.state.history;
            final colorScheme = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Histórico',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (history.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _apply(_controller.clearHistory);
                              setSheetState(() {});
                            },
                            child: const Text('Limpar'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (history.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'Nenhum cálculo recente',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: history.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                          itemBuilder: (context, index) {
                            final entry = history[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              title: Text(
                                entry.expression,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              trailing: Text(
                                entry.result,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Tempo'),
        centerTitle: false,
        actions: [
          IconButton(
            key: const Key('history_button'),
            icon: const Icon(Icons.history),
            tooltip: 'Histórico',
            onPressed: _showHistorySheet,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableWidth = constraints.maxWidth;
                  final availableHeight = constraints.maxHeight;
                  const double spacing = 16;
                  final double usableHeight =
                      (availableHeight - spacing).clamp(0.0, double.infinity);

                  final double idealKeypadHeight = availableWidth * 0.86;
                  final double minKeypadHeight = usableHeight * 0.40;
                  final double maxKeypadHeight = usableHeight * 0.50;
                  final double keypadHeight = idealKeypadHeight.clamp(
                    minKeypadHeight,
                    maxKeypadHeight,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _DisplayPanel(
                          key: const Key('display_panel'),
                          state: state,
                        ),
                      ),
                      const SizedBox(height: spacing),
                      SizedBox(
                        key: const Key('keypad_panel'),
                        height: keypadHeight,
                        child: _KeypadPanel(
                          pendingOperator: state.pendingOperator,
                          onDigit: (digit) =>
                              _apply(() => _controller.inputDigit(digit)),
                          onColon: () => _apply(_controller.inputColon),
                          onBackspace: () => _apply(_controller.backspace),
                          onClear: () => _apply(_controller.clear),
                          onOperator: (op) =>
                              _apply(() => _controller.selectOperator(op)),
                          onEquals: () => _apply(_controller.evaluate),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DisplayPanel extends StatelessWidget {
  const _DisplayPanel({super.key, required this.state});

  final TimeCalculatorState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final hasError = state.errorMessage != null;
    final statusText =
        state.errorMessage ?? state.readableSubtitle ?? 'Formato HH:MM';
    final statusColor =
        hasError ? colorScheme.error : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: hasError
              ? colorScheme.error.withValues(alpha: 0.6)
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 24,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                state.expressionText,
                key: const Key('expression_display'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  state.displayText,
                  key: const Key('main_display'),
                  maxLines: 1,
                  style: textTheme.displayLarge?.copyWith(
                    fontSize: 64,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.5,
                    color: state.isPlaceholder
                        ? colorScheme.onSurface.withValues(alpha: 0.38)
                        : colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 22,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                statusText,
                key: const Key('status_display'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: statusColor,
                  fontWeight: hasError ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeypadPanel extends StatelessWidget {
  const _KeypadPanel({
    required this.pendingOperator,
    required this.onDigit,
    required this.onColon,
    required this.onBackspace,
    required this.onClear,
    required this.onOperator,
    required this.onEquals,
  });

  final TimeOperator? pendingOperator;
  final ValueChanged<String> onDigit;
  final VoidCallback onColon;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final ValueChanged<TimeOperator> onOperator;
  final VoidCallback onEquals;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _digitButton('7', colorScheme),
              const SizedBox(width: 10),
              _digitButton('8', colorScheme),
              const SizedBox(width: 10),
              _digitButton('9', colorScheme),
              const SizedBox(width: 10),
              Expanded(
                child: _CalculatorButton(
                  key: const Key('key_backspace'),
                  backgroundColor: colorScheme.surfaceContainerHigh,
                  foregroundColor: colorScheme.onSurface,
                  onPressed: onBackspace,
                  child: const Icon(Icons.backspace_outlined, size: 24),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _digitButton('4', colorScheme),
              const SizedBox(width: 10),
              _digitButton('5', colorScheme),
              const SizedBox(width: 10),
              _digitButton('6', colorScheme),
              const SizedBox(width: 10),
              _operatorButton(TimeOperator.subtract, colorScheme),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _digitButton('1', colorScheme),
              const SizedBox(width: 10),
              _digitButton('2', colorScheme),
              const SizedBox(width: 10),
              _digitButton('3', colorScheme),
              const SizedBox(width: 10),
              _operatorButton(TimeOperator.add, colorScheme),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CalculatorButton(
                  key: const Key('key_clear'),
                  backgroundColor: colorScheme.errorContainer,
                  foregroundColor: colorScheme.onErrorContainer,
                  onPressed: onClear,
                  child: const Text('C'),
                ),
              ),
              const SizedBox(width: 10),
              _digitButton('0', colorScheme),
              const SizedBox(width: 10),
              Expanded(
                child: _CalculatorButton(
                  key: const Key('key_colon'),
                  backgroundColor: colorScheme.surfaceContainerHigh,
                  foregroundColor: colorScheme.onSurface,
                  onPressed: onColon,
                  child: const Text(':'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CalculatorButton(
                  key: const Key('key_equals'),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  onPressed: onEquals,
                  child: const Text('='),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _digitButton(String digit, ColorScheme colorScheme) {
    return Expanded(
      child: _CalculatorButton(
        key: Key('key_$digit'),
        backgroundColor: colorScheme.surfaceContainerLowest,
        foregroundColor: colorScheme.onSurface,
        onPressed: () => onDigit(digit),
        child: Text(digit),
      ),
    );
  }

  Widget _operatorButton(TimeOperator op, ColorScheme colorScheme) {
    final isActive = pendingOperator == op;
    final keyName = op == TimeOperator.add ? 'key_add' : 'key_subtract';

    return Expanded(
      child: _CalculatorButton(
        key: Key(keyName),
        backgroundColor: isActive
            ? colorScheme.primary
            : colorScheme.secondaryContainer,
        foregroundColor: isActive
            ? colorScheme.onPrimary
            : colorScheme.onSecondaryContainer,
        onPressed: () => onOperator(op),
        child: Text(op.symbol),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    super.key,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    required this.child,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: foregroundColor,
        );

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: DefaultTextStyle.merge(
            style: textStyle,
            child: IconTheme.merge(
              data: IconThemeData(color: foregroundColor),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
