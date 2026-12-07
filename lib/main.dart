
import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData.dark(),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String display = '0';

  double? firstNumber;
  String? operation;

  bool waitingForNumber = false;
  bool hasError = false;

  String? lastOperation;
  double? lastNumber;

  double _number() => double.tryParse(display) ?? 0;

  String _format(double number) {
    if (!number.isFinite) return 'Error';

    if (number.abs() >= 1e12) {
      return number.toStringAsExponential(6);
    }

    String result = number.toStringAsFixed(8);

    result = result.replaceAll(RegExp(r'0+$'), '');
    result = result.replaceAll(RegExp(r'\.$'), '');

    return result == '-0' || result.isEmpty ? '0' : result;
  }

  void _resetError() {
    if (hasError) {
      display = '0';
      hasError = false;
      firstNumber = null;
      operation = null;
      lastOperation = null;
      lastNumber = null;
    }
  }

  void _inputNumber(String value) {
    setState(() {
      _resetError();

      if (waitingForNumber) {
        display = value;
        waitingForNumber = false;
      } else if (display == '0') {
        display = value;
      } else if (display.replaceAll('-', '').length < 15) {
        display += value;
      }
    });
  }

  void _decimal() {
    setState(() {
      _resetError();

      if (waitingForNumber) {
        display = '0.';
        waitingForNumber = false;
      } else if (!display.contains('.')) {
        display += '.';
      }
    });
  }

  double? _calculate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
      default:
        return b;
    }
  }

  void _chooseOperation(String op) {
    setState(() {
      _resetError();

      double current = _number();

      if (operation != null && !waitingForNumber) {
        double? result = _calculate(
          firstNumber!,
          current,
          operation!,
        );

        if (result == null) {
          display = 'Error';
          hasError = true;
          return;
        }

        display = _format(result);
        current = result;
      }

      firstNumber = current;
      operation = op;
      waitingForNumber = true;
      lastOperation = null;
      lastNumber = null;
    });
  }

  void _equals() {
    setState(() {
      _resetError();

      if (operation != null &&
          firstNumber != null &&
          !waitingForNumber) {
        double second = _number();

        double? result = _calculate(
          firstNumber!,
          second,
          operation!,
        );

        if (result == null) {
          display = 'Error';
          hasError = true;
          return;
        }

        display = _format(result);

        lastOperation = operation;
        lastNumber = second;

        firstNumber = null;
        operation = null;
        waitingForNumber = true;
      } else if (lastOperation != null && lastNumber != null) {
        double? result = _calculate(
          _number(),
          lastNumber!,
          lastOperation!,
        );

        if (result == null) {
          display = 'Error';
          hasError = true;
          return;
        }

        display = _format(result);
      }
    });
  }

  void _clear() {
    setState(() {
      display = '0';
      firstNumber = null;
      operation = null;
      waitingForNumber = false;
      lastOperation = null;
      lastNumber = null;
      hasError = false;
    });
  }

  void _toggleSign() {
    setState(() {
      _resetError();

      if (display != '0') {
        display = display.startsWith('-')
            ? display.substring(1)
            : '-$display';
      }
    });
  }

  void _percentage() {
    setState(() {
      _resetError();
      display = _format(_number() / 100);
    });
  }

  Widget _button(
    String text, {
    Color color = const Color(0xFF292929),
    Color textColor = Colors.white,
    int flex = 1,
    required VoidCallback onTap,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: color,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 27,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<Widget> buttons) {
    return Expanded(
      child: Row(
        children: buttons,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF9F0A);
    const lightGray = Color(0xFFA5A5A5);
    const darkButton = Color(0xFF292929);

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Calculator display
              Container(
                alignment: Alignment.centerRight,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    display,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 76,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // First row
              _row([
                _button(
                  'AC',
                  color: lightGray,
                  textColor: Colors.black,
                  onTap: _clear,
                ),
                _button(
                  '+/-',
                  color: lightGray,
                  textColor: Colors.black,
                  onTap: _toggleSign,
                ),
                _button(
                  '%',
                  color: lightGray,
                  textColor: Colors.black,
                  onTap: _percentage,
                ),
                _button(
                  '÷',
                  color: orange,
                  onTap: () => _chooseOperation('÷'),
                ),
              ]),

              // Second row
              _row([
                _button('7', onTap: () => _inputNumber('7')),
                _button('8', onTap: () => _inputNumber('8')),
                _button('9', onTap: () => _inputNumber('9')),
                _button(
                  '×',
                  color: orange,
                  onTap: () => _chooseOperation('×'),
                ),
              ]),

              // Third row
              _row([
                _button('4', onTap: () => _inputNumber('4')),
                _button('5', onTap: () => _inputNumber('5')),
                _button('6', onTap: () => _inputNumber('6')),
                _button(
                  '−',
                  color: orange,
                  onTap: () => _chooseOperation('−'),
                ),
              ]),

              // Fourth row
              _row([
                _button('1', onTap: () => _inputNumber('1')),
                _button('2', onTap: () => _inputNumber('2')),
                _button('3', onTap: () => _inputNumber('3')),
                _button(
                  '+',
                  color: orange,
                  onTap: () => _chooseOperation('+'),
                ),
              ]),

              // Fifth row
              _row([
                _button(
                  '0',
                  flex: 2,
                  onTap: () => _inputNumber('0'),
                ),
                _button('.', onTap: _decimal),
                _button(
                  '=',
                  color: orange,
                  onTap: _equals,
                ),
              ]),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
