import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeData currentTheme = ThemeData.light().copyWith(
    colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.orange)
        .copyWith(secondary: Colors.grey[800]),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.orange),
  );

  void changeTheme(ThemeData theme) {
    setState(() {
      currentTheme = theme;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: currentTheme,
      home: Calculator(changeTheme: changeTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Calculator extends StatefulWidget {
  final Function(ThemeData) changeTheme;
  const Calculator({super.key, required this.changeTheme});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String equation = "";
  String display = "0";
  List<String> history = [];

  void press(String value) {
    if (value == "C") {
      setState(() {
        equation = "";
        display = "0";
      });
      return;
    }

    if (value == "DEL") {
      setState(() {
        if (equation.isNotEmpty) {
          equation = equation.substring(0, equation.length - 1);
          display = equation.isEmpty ? "0" : equation;
        }
      });
      return;
    }

    if (value == "=") {
      try {
        Parser p = Parser();
        Expression exp = p.parse(equation.replaceAll('√', 'sqrt'));
        double eval = exp.evaluate(EvaluationType.REAL, ContextModel());
        addToHistory("$equation = $eval");
        setState(() {
          display = eval.toString();
          equation = eval.toString();
        });
      } catch (e) {
        setState(() {
          display = "Ошибка";
        });
      }
      return;
    }

    setState(() {
      equation += value;
      display = equation;
    });
  }

  void addToHistory(String h) {
    history.insert(0, h);
    if (history.length > 20) history.removeLast();
  }

  Widget button(String text, {Color? color, double size = 60}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeInOut,
          height: size,
          child: ElevatedButton(
            onPressed: () => press(text),
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? Theme.of(context).colorScheme.secondary,
              shape: const CircleBorder(),
            ),
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 26,
                  color: color != null ? Colors.white : Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Калькулятор"),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(changeTheme: widget.changeTheme),
                ),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            alignment: Alignment.centerRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(equation,
                    style: TextStyle(
                        fontSize: 22,
                        color: theme.textTheme.bodySmall?.color ?? Colors.grey)),
                const SizedBox(height: 5),
                Text(display,
                    style: TextStyle(
                        fontSize: 40,
                        color: theme.textTheme.bodyLarge?.color ?? Colors.white)),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(children: [
                  button("7", color: theme.colorScheme.secondary),
                  button("8", color: theme.colorScheme.secondary),
                  button("9", color: theme.colorScheme.secondary),
                  button("/", color: theme.primaryColor),
                ]),
                Row(children: [
                  button("4", color: theme.colorScheme.secondary),
                  button("5", color: theme.colorScheme.secondary),
                  button("6", color: theme.colorScheme.secondary),
                  button("*", color: theme.primaryColor),
                ]),
                Row(children: [
                  button("1", color: theme.colorScheme.secondary),
                  button("2", color: theme.colorScheme.secondary),
                  button("3", color: theme.colorScheme.secondary),
                  button("-", color: theme.primaryColor),
                ]),
                Row(children: [
                  button(".", color: theme.colorScheme.secondary),
                  button("0", color: theme.colorScheme.secondary),
                  button("%", color: theme.primaryColor),
                  button("+", color: theme.primaryColor),
                ]),
                Row(children: [
                  button("√", color: theme.primaryColor),
                  button("DEL", color: Colors.red),
                  button("C", color: Colors.red),
                  button("=", color: Colors.green),
                ]),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: history
                        .map((e) => ListTile(
                              title: Text(e,
                                  style: TextStyle(
                                      color: theme.textTheme.bodyLarge?.color ??
                                          Colors.white)),
                            ))
                        .toList(),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final Function(ThemeData) changeTheme;
  const SettingsScreen({super.key, required this.changeTheme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Настройки")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Выберите тему", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 15,
              children: [
                ElevatedButton(
                    onPressed: () => changeTheme(ThemeData.light().copyWith(
                          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.orange)
                              .copyWith(secondary: Colors.grey[800]),
                          scaffoldBackgroundColor: Colors.white,
                          appBarTheme: const AppBarTheme(backgroundColor: Colors.orange),
                        )),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                    child: const Text("Светлая", style: TextStyle(color: Colors.black))),
                ElevatedButton(
                    onPressed: () => changeTheme(ThemeData.dark().copyWith(
                          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.orange)
                              .copyWith(secondary: Colors.grey[700]),
                          scaffoldBackgroundColor: Colors.black,
                          appBarTheme: const AppBarTheme(backgroundColor: Colors.grey),
                        )),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[900]),
                    child: const Text("Тёмная", style: TextStyle(color: Colors.white))),
                ElevatedButton(
                    onPressed: () => changeTheme(ThemeData(
                          scaffoldBackgroundColor: Colors.pink[100],
                          primaryColor: Colors.pink,
                          colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Colors.pink[300]),
                          appBarTheme: const AppBarTheme(backgroundColor: Colors.pink),
                        )),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
                    child: const Text("Розовая", style: TextStyle(color: Colors.white))),
                ElevatedButton(
                    onPressed: () => changeTheme(ThemeData(
                          scaffoldBackgroundColor: Colors.orange[100],
                          primaryColor: Colors.orange,
                          colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Colors.orange[300]),
                          appBarTheme: const AppBarTheme(backgroundColor: Colors.orange),
                        )),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Text("Оранжевая", style: TextStyle(color: Colors.white))),
              ],
            )
          ],
        ),
      ),
    );
  }
}
