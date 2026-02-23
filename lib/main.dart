import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rocket Launch Controller',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _counter = 0;
  bool _hasShownLiftoffDialog = false;

  Color _statusColor(int value) {
    if (value == 0) return Colors.red;
    if (value <= 50) return Colors.orange;
    return Colors.green;
  }

  void _setCounter(int newValue) {
    final int clamped = newValue.clamp(0, 100);

    setState(() {
      _counter = clamped;

      // Reset dialog trigger when leaving 100
      if (_counter < 100) {
        _hasShownLiftoffDialog = false;
      }
    });

    // Bonus: show popup exactly when it first reaches 100
    if (clamped == 100 && !_hasShownLiftoffDialog) {
      _hasShownLiftoffDialog = true;

      // Ensure dialog runs after the UI updates
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Launch Successful'),
            content: const Text('LIFTOFF! The rocket has launched.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      });
    }
  }

  void _increment() {
    if (_counter >= 100) return;
    _setCounter(_counter + 1);
  }

  void _decrement() {
    if (_counter <= 0) return;
    _setCounter(_counter - 1);
  }

  void _reset() {
    _setCounter(0);
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _statusColor(_counter);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rocket Launch Controller'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                alignment: Alignment.center,
                color: Colors.blue.withOpacity(0.12),
                child: Text(
                  _counter == 100 ? 'LIFTOFF!' : '$_counter',
                  style: TextStyle(
                    fontSize: 50.0,
                    fontWeight: FontWeight.bold,
                    color: _counter == 100 ? Colors.blueGrey : statusColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Slider(
              min: 0,
              max: 100,
              value: _counter.toDouble(),
              onChanged: (double value) {
                _setCounter(value.toInt());
              },
              activeColor: Colors.blue,
              inactiveColor: Colors.red,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _increment,
                  child: const Text('Ignite'),
                ),
                ElevatedButton(
                  onPressed: _decrement,
                  child: const Text('Decrement'),
                ),
                OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Status: ${_counter == 0 ? "Idle" : _counter == 100 ? "Launch" : "Fueling"}',
              style: TextStyle(
                fontSize: 16,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}