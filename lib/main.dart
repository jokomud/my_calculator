import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Warna utama aplikasi
const Color kOrange = Color(0xFFFF9500);
const Color kGrey = Color(0xFFA5A5A5);
const Color kDark = Color(0xFF333333);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Calculator',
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
  static const int maxDigits = 15;

  String display = '0';
  String expression = '';

  double firstNumber = 0;
  double percentValue = 0;

  String operator = '';

  bool isPercent = false;
  bool newNumber = false;
  bool hasResult = false;

  // true selama operan kedua belum diketik (setelah operator ditekan)
  bool awaitingOperand = false;

  final List<String> history = [];

  String formatNumber(double number) {
    if (!number.isFinite) return 'Error';
    if (number == 0) return '0';

    if (number.abs() >= 1e12 || number.abs() < 1e-8) {
      return number.toStringAsPrecision(8);
    }

    if (number % 1 == 0) {
      return number.toInt().toString();
    }

    return number
        .toStringAsFixed(8)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  void inputNumber(String number) {
    setState(() {
      awaitingOperand = false;

      if (display == 'Error' || hasResult) {
        display = number == '.' ? '0.' : number;
        expression = '';
        operator = '';
        isPercent = false;
        percentValue = 0;
        hasResult = false;
        newNumber = false;
        return;
      }

      if (newNumber) {
        display = number == '.' ? '0.' : number;
        newNumber = false;
        isPercent = false;
        return;
      }

      if (number == '.') {
        if (!display.contains('.')) {
          display = display.isEmpty ? '0.' : '$display.';
        }
        return;
      }

      // Batasi jumlah digit agar angka tidak terlalu panjang
      final digitCount = display.replaceAll(RegExp(r'[-.]'), '').length;
      if (digitCount >= maxDigits) return;

      if (display == '0') {
        display = number;
      } else {
        display += number;
      }
    });
  }

  void chooseOperator(String op) {
    if (display == 'Error') return;

    setState(() {
      // Operator ditekan lagi sebelum angka kedua diketik: cukup ganti operator
      if (operator.isNotEmpty && awaitingOperand) {
        operator = op;
        expression = '${formatNumber(firstNumber)} $op';
        return;
      }

      // Perhitungan berantai (juga berlaku setelah tombol %)
      if (operator.isNotEmpty && !awaitingOperand && !hasResult) {
        _calculateInternal();
      }

      firstNumber = double.tryParse(display) ?? 0;
      operator = op;

      expression = '${formatNumber(firstNumber)} $op';
      display = '0';

      percentValue = 0;
      isPercent = false;
      newNumber = false;
      hasResult = false;
      awaitingOperand = true;
    });
  }

  void pressPercent() {
    if (operator.isEmpty ||
        newNumber ||
        awaitingOperand ||
        display == 'Error') {
      return;
    }

    setState(() {
      percentValue = double.tryParse(display) ?? 0;
      isPercent = true;

      expression =
      '${formatNumber(firstNumber)} $operator ${formatNumber(percentValue)}%';

      display = '0';
      newNumber = true;
    });
  }

  void toggleSign() {
    if (display == 'Error' || display == '0') return;

    setState(() {
      display = display.startsWith('-') ? display.substring(1) : '-$display';
    });
  }

  void _calculateInternal() {
    final secondNumber =
    isPercent ? percentValue : (double.tryParse(display) ?? 0);

    double result = 0;

    switch (operator) {
      case '+':
        result = isPercent
            ? firstNumber + (firstNumber * secondNumber / 100)
            : firstNumber + secondNumber;
        break;

      case '-':
        result = isPercent
            ? firstNumber - (firstNumber * secondNumber / 100)
            : firstNumber - secondNumber;
        break;

      case '×':
        double multiplier = isPercent ? secondNumber / 100 : secondNumber;
        result = firstNumber * multiplier;
        break;

      case '÷':
        double divisor = isPercent ? secondNumber / 100 : secondNumber;

        if (divisor == 0) {
          history.insert(
            0,
            '${formatNumber(firstNumber)} ÷ 0 = Error',
          );

          expression = '${formatNumber(firstNumber)} ÷ 0 =';
          display = 'Error';
          operator = '';
          isPercent = false;
          percentValue = 0;
          newNumber = true;
          hasResult = true;
          awaitingOperand = false;
          return;
        }

        result = firstNumber / divisor;
        break;
    }

    final firstText = formatNumber(firstNumber);
    final secondText = isPercent
        ? '${formatNumber(secondNumber)}%'
        : formatNumber(secondNumber);
    final resultText = formatNumber(result);

    history.insert(
      0,
      '$firstText $operator $secondText = $resultText',
    );

    expression = '$firstText $operator $secondText =';
    display = resultText;

    firstNumber = result;
    operator = '';
    percentValue = 0;
    isPercent = false;
    newNumber = true;
    hasResult = true;
    awaitingOperand = false;
  }

  void calculate() {
    if (operator.isEmpty || awaitingOperand || display == 'Error') return;

    setState(() {
      _calculateInternal();
    });
  }

  void clearAll() {
    setState(() {
      display = '0';
      expression = '';
      firstNumber = 0;
      percentValue = 0;
      operator = '';
      isPercent = false;
      newNumber = false;
      hasResult = false;
      awaitingOperand = false;
    });
  }

  void deleteNumber() {
    setState(() {
      if (display == 'Error' || hasResult) {
        display = '0';
        expression = '';
        operator = '';
        percentValue = 0;
        isPercent = false;
        newNumber = false;
        hasResult = false;
        awaitingOperand = false;
        return;
      }

      if (isPercent) {
        isPercent = false;
        percentValue = 0;
        expression = '${formatNumber(firstNumber)} $operator';
        display = '0';
        newNumber = false;
        awaitingOperand = true;
        return;
      }

      if (newNumber) {
        display = '0';
        newNumber = false;
        return;
      }

      if (display.length > 1) {
        display = display.substring(0, display.length - 1);

        if (display == '-') {
          display = '0';
        }
      } else {
        display = '0';
      }
    });
  }

  Widget calcButton(
      String text, {
        Color color = kDark,
        Color textColor = Colors.white,
        VoidCallback? onTap,
      }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 72,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: textColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(40),
              ),
            ),
            onPressed: onTap,
            child: Text(
              text,
              style: const TextStyle(fontSize: 25),
            ),
          ),
        ),
      ),
    );
  }

  void showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF222222),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SizedBox(
              height: 350,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Riwayat Perhitungan',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                        TextButton(
                          onPressed: history.isEmpty
                              ? null
                              : () {
                            history.clear();
                            setSheetState(() {});
                          },
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: kOrange),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: history.isEmpty
                        ? const Center(child: Text('Belum ada riwayat'))
                        : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(history[index]),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('My Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: showHistory,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    expression,
                    style: const TextStyle(
                      color: kOrange,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      display,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                calcButton(
                  'AC',
                  color: kGrey,
                  textColor: Colors.black,
                  onTap: clearAll,
                ),
                calcButton(
                  '⌫',
                  color: kGrey,
                  textColor: Colors.black,
                  onTap: deleteNumber,
                ),
                calcButton(
                  '÷',
                  color: kOrange,
                  onTap: () => chooseOperator('÷'),
                ),
                calcButton(
                  '×',
                  color: kOrange,
                  onTap: () => chooseOperator('×'),
                ),
              ],
            ),
            Row(
              children: [
                for (var n in ['7', '8', '9'])
                  calcButton(n, onTap: () => inputNumber(n)),
                calcButton(
                  '-',
                  color: kOrange,
                  onTap: () => chooseOperator('-'),
                ),
              ],
            ),
            Row(
              children: [
                for (var n in ['4', '5', '6'])
                  calcButton(n, onTap: () => inputNumber(n)),
                calcButton(
                  '+',
                  color: kOrange,
                  onTap: () => chooseOperator('+'),
                ),
              ],
            ),
            Row(
              children: [
                for (var n in ['1', '2', '3'])
                  calcButton(n, onTap: () => inputNumber(n)),
                calcButton('=', color: kOrange, onTap: calculate),
              ],
            ),
            Row(
              children: [
                calcButton('0', onTap: () => inputNumber('0')),
                calcButton('.', onTap: () => inputNumber('.')),
                calcButton(
                  '±',
                  color: kGrey,
                  textColor: Colors.black,
                  onTap: toggleSign,
                ),
                calcButton('%', color: kOrange, onTap: pressPercent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}