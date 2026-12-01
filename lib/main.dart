import 'package:flutter/material.dart';

import 'tip_coach.dart';

void main() {
  runApp(const MyApp());
}

// 🧓 Great-Grandparent
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Pals Signup',
      debugShowCheckedModeBanner: false,
      // Visual theme choice: teal "pet adoption" look instead of the purple starter.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const SignupPage(),
    );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.tipCoach});

  /// Injectable so tests can use a zero-delay coach.
  final TipCoach? tipCoach;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

enum TipStatus { idle, loading, success, error }

class _SignupPageState extends State<SignupPage> {
  // 🔑 The Global Key - acts like a remote control for the form
  final _formKey = GlobalKey<FormState>();

  // 📝 Controllers to track what the user types
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 💡 Task A state (kept separate from the form)
  late final TipCoach _coach = widget.tipCoach ?? TipCoach();
  TipStatus _tipStatus = TipStatus.idle;
  String? _tipText;
  String? _tipError;
  bool _simulateTipFailure = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _getTip() async {
    setState(() {
      _tipStatus = TipStatus.loading;
      _tipError = null;
    });
    try {
      // Only the fixed category goes in. No name, email, or password.
      final tip = await _coach.getTip(kTipCategory,
          simulateFailure: _simulateTipFailure);
      if (!mounted) return;
      setState(() {
        _tipText = tip;
        _tipStatus = TipStatus.success;
      });
    } on TipUnavailableException catch (e) {
      if (!mounted) return;
      setState(() {
        _tipError = e.message;
        _tipStatus = TipStatus.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( // 👨 Parent
      appBar: AppBar(
        title: const Text('Pet Pals: Join the Adoption Club'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form( // 👶 Child
          key: _formKey,
          child: Column(
            children: [
              const Text('🐾', style: TextStyle(fontSize: 48)),
              const Text(
                'Create Your Account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // 👤 Name Field
              TextFormField(
                key: const Key('nameField'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 📧 Email Field
              TextFormField(
                key: const Key('emailField'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 🔒 Password Field
              TextFormField(
                key: const Key('passwordField'),
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // 🚀 Sign Up Button (only the validators decide success)
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Demo signup complete — your form passed validation!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: const Text('Sign Up', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 32),
              const Divider(),
              _buildTipCard(),
            ],
          ),
        ),
      ),
    );
  }

  // 💡 Task A: Local AI Signup Coach simulation
  Widget _buildTipCard() {
    final loading = _tipStatus == TipStatus.loading;
    return Card(
      color: Colors.teal.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Signup Coach',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text(
              'Preset demo tips stored in this app — not AI output. '
              'Tips never check or approve your signup.',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            if (_tipStatus == TipStatus.loading)
              const Row(children: [
                SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 12),
                Text('Finding a tip…'),
              ]),
            if (_tipStatus == TipStatus.success && _tipText != null)
              Text(_tipText!, key: const Key('tipText')),
            if (_tipStatus == TipStatus.error)
              Text(
                _tipError ?? 'Tip unavailable.',
                key: const Key('tipError'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: loading ? null : _getTip,
                  icon: Icon(_tipStatus == TipStatus.error
                      ? Icons.refresh
                      : Icons.lightbulb_outline),
                  label: Text(_tipStatus == TipStatus.error
                      ? 'Retry'
                      : 'Get a signup tip'),
                ),
              ],
            ),
            SwitchListTile(
              key: const Key('simulateFailure'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('Demo: simulate tip data failure'),
              value: _simulateTipFailure,
              onChanged: (v) => setState(() => _simulateTipFailure = v),
            ),
          ],
        ),
      ),
    );
  }
}
