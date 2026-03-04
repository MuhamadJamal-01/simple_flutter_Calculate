import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui';

void main() {
  runApp(const AdvancedCalculatorApp());
}

class AdvancedCalculatorApp extends StatefulWidget {
  const AdvancedCalculatorApp({super.key});

  @override
  State<AdvancedCalculatorApp> createState() => _AdvancedCalculatorAppState();
}

class _AdvancedCalculatorAppState extends State<AdvancedCalculatorApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Titanium Calc Pro',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.dark,
        ),
      ),
      home: CalculatorHome(onThemeToggle: _toggleTheme),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  final VoidCallback onThemeToggle;
  const CalculatorHome({super.key, required this.onThemeToggle});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  String _expression = "";
  String _result = "0";
  bool _isScientific = false;
  final List<String> _history = [];

  void _onPressed(String label) {
    HapticFeedback.lightImpact();
    setState(() {
      if (label == "AC") {
        _expression = "";
        _result = "0";
      } else if (label == "⌫") {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (label == "=") {
        _calculate();
      } else if (["sin", "cos", "tan", "log", "sqrt"].contains(label)) {
        _expression += "$label(";
      } else if (label == "π") {
        _expression += "π";
      } else if (label == "e") {
        _expression += "e";
      } else {
        if (_expression == _result && _result != "0") {
          _expression = label;
        } else {
          _expression += label;
        }
      }
    });
  }

  void _calculate() {
    if (_expression.isEmpty) return;
    try {
      final parser = ExpressionParser();
      double eval = parser.evaluate(_expression);

      String res = eval.toString();
      if (res.endsWith(".0")) res = res.substring(0, res.length - 2);

      setState(() {
        _history.insert(0, "$_expression = $res");
        if (_history.length > 20) _history.removeLast();
        _result = res;
        _expression = res;
      });
    } catch (e) {
      setState(() => _result = "Error");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.surface,
                  theme.colorScheme.primaryContainer
                      .withAlpha((0.05 * 255).round()),
                  theme.colorScheme.secondaryContainer
                      .withAlpha((0.1 * 255).round()),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(theme),
                _buildDisplay(theme),
                const SizedBox(height: 5),
                _buildScientificToggle(theme),
                Expanded(flex: 5, child: _buildKeypad(theme)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton.filledTonal(
            icon: const Icon(Icons.history_rounded, size: 18),
            onPressed: () => _showHistory(theme),
          ),
          Column(
            children: [
              Text(
                "TITANIUM",
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 4,
                  fontWeight: FontWeight.w900,
                  color:
                      theme.colorScheme.primary.withAlpha((0.5 * 255).round()),
                ),
              ),
              Text(
                "CALC PRO",
                style: theme.textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          IconButton.filledTonal(
            icon: Icon(
                theme.brightness == Brightness.light
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                size: 18),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay(ThemeData theme) {
    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha((0.4 * 255).round()),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color:
                      theme.colorScheme.primary.withAlpha((0.1 * 255).round()),
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "RAD",
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const Icon(Icons.more_horiz,
                          size: 14, color: Colors.grey),
                    ],
                  ),
                  const Spacer(),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _expression.isEmpty ? " " : _expression,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant
                            .withAlpha((0.7 * 255).round()),
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    child: Text(
                      _result,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScientificToggle(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            "Scientific",
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.secondary),
          ),
          const SizedBox(width: 4),
          Transform.scale(
            scale: 0.7,
            child: Switch(
              value: _isScientific,
              onChanged: (v) => setState(() => _isScientific = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest
            .withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
            color: theme.colorScheme.outlineVariant
                .withAlpha((0.1 * 255).round())),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          if (_isScientific) ...[
            Expanded(
                child: _buildRow(["sin", "cos", "tan", "sqrt"], isSci: true)),
            Expanded(child: _buildRow(["log", "^", "π", "e"], isSci: true)),
          ],
          Expanded(child: _buildRow(["AC", "(", ")", "÷"], isOp: true)),
          Expanded(child: _buildRow(["7", "8", "9", "×"])),
          Expanded(child: _buildRow(["4", "5", "6", "-"])),
          Expanded(child: _buildRow(["1", "2", "3", "+"])),
          Expanded(child: _buildRow(["0", ".", "⌫", "="])),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> labels,
      {bool isOp = false, bool isSci = false}) {
    return Row(
      children: labels
          .map((l) => Expanded(
                child: _buildButton(l, isOp, isSci),
              ))
          .toList(),
    );
  }

  Widget _buildButton(String label, bool isOp, bool isSci) {
    final theme = Theme.of(context);
    bool isSpecial = ["÷", "×", "-", "+", "="].contains(label);
    bool isAction = ["AC", "⌫"].contains(label);

    Color bgColor;
    Color textColor;

    if (label == "=") {
      bgColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onPrimary;
    } else if (isSpecial) {
      bgColor =
          theme.colorScheme.primaryContainer.withAlpha((0.8 * 255).round());
      textColor = theme.colorScheme.onPrimaryContainer;
    } else if (isAction) {
      bgColor = theme.colorScheme.errorContainer.withAlpha((0.7 * 255).round());
      textColor = theme.colorScheme.onErrorContainer;
    } else if (isSci) {
      bgColor =
          theme.colorScheme.secondaryContainer.withAlpha((0.3 * 255).round());
      textColor = theme.colorScheme.onSecondaryContainer;
    } else if (isOp) {
      bgColor = theme.colorScheme.surfaceContainerHighest
          .withAlpha((0.6 * 255).round());
      textColor = theme.colorScheme.onSurfaceVariant;
    } else {
      bgColor = theme.colorScheme.surface.withAlpha((0.8 * 255).round());
      textColor = theme.colorScheme.onSurface;
    }

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        elevation: label == "=" ? 4 : 0,
        child: InkWell(
          onTap: () => _onPressed(label),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: FittedBox(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight:
                        isSpecial || isOp ? FontWeight.w900 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showHistory(ThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("History",
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () {
                      setState(() => _history.clear());
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_sweep_outlined,
                        color: Colors.red),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: _history.isEmpty
                    ? const Center(child: Text("No history yet"))
                    : ListView.builder(
                        controller: controller,
                        itemCount: _history.length,
                        itemBuilder: (c, i) => ListTile(
                          title: Text(_history[i],
                              style: theme.textTheme.bodyLarge),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpressionParser {
  double evaluate(String expression) {
    expression = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', math.pi.toString())
        .replaceAll('e', math.e.toString());

    return _parseExpression(expression);
  }

  double _parseExpression(String exp) {
    List<String> tokens = _tokenize(exp);
    if (tokens.isEmpty) return 0;
    return _eval(tokens);
  }

  List<String> _tokenize(String exp) {
    final List<String> tokens = [];
    String currentToken = "";

    for (int i = 0; i < exp.length; i++) {
      String char = exp[i];
      if ("0123456789.".contains(char)) {
        currentToken += char;
      } else if ("+-*/^()".contains(char)) {
        if (currentToken.isNotEmpty) {
          tokens.add(currentToken);
          currentToken = "";
        }
        tokens.add(char);
      } else if (RegExp(r'[a-z]').hasMatch(char)) {
        currentToken += char;
      }
    }
    if (currentToken.isNotEmpty) tokens.add(currentToken);
    return tokens;
  }

  double _eval(List<String> tokens) {
    try {
      if (tokens.contains('sin')) {
        return math.sin(double.parse(tokens[tokens.indexOf('sin') + 2]));
      }
      if (tokens.contains('cos')) {
        return math.cos(double.parse(tokens[tokens.indexOf('cos') + 2]));
      }
      if (tokens.contains('tan')) {
        return math.tan(double.parse(tokens[tokens.indexOf('tan') + 2]));
      }
      if (tokens.contains('sqrt')) {
        return math.sqrt(double.parse(tokens[tokens.indexOf('sqrt') + 2]));
      }
      if (tokens.contains('log')) {
        return math.log(double.parse(tokens[tokens.indexOf('log') + 2])) /
            math.ln10;
      }

      if (tokens.contains('+')) {
        int idx = tokens.indexOf('+');
        return double.parse(tokens[idx - 1]) + double.parse(tokens[idx + 1]);
      }
      if (tokens.contains('-')) {
        int idx = tokens.indexOf('-');
        return double.parse(tokens[idx - 1]) - double.parse(tokens[idx + 1]);
      }
      if (tokens.contains('*')) {
        int idx = tokens.indexOf('*');
        return double.parse(tokens[idx - 1]) * double.parse(tokens[idx + 1]);
      }
      if (tokens.contains('/')) {
        int idx = tokens.indexOf('/');
        return double.parse(tokens[idx - 1]) / double.parse(tokens[idx + 1]);
      }

      return double.parse(tokens[0]);
    } catch (e) {
      return 0.0;
    }
  }
}
