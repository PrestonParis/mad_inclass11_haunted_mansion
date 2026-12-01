import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

/// 🎉 The Ballroom — reached only through a valid signup (pushReplacement).
class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key, required this.userName});

  final String userName;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    _confetti.play(); // 🎉 fire the cannon once, on arrival
  }

  @override
  void dispose() {
    _confetti.dispose(); // every controller gets a proper burial
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('\u{1F383}', style: TextStyle(fontSize: 72)),
                  Text(
                    'Welcome, ${widget.userName}!',
                    key: const Key('welcomeName'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Your haunted guest pass is confirmed.'),
                  const Text('Breakfast is served at midnight.',
                      style: TextStyle(color: Colors.white60)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.popUntil(
                        context, (route) => route.isFirst),
                    child: const Text('Back to the Foyer'),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 25,
              // Halloween palette instead of the default rainbow
              colors: const [
                Colors.deepOrange,
                Colors.purple,
                Colors.lightGreenAccent,
                Colors.white,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
