import 'package:flutter/material.dart';

import '../tip_coach.dart';
import 'success_screen.dart';

/// 🧪 The Laboratory — the Activity 10 form, plus three potions:
/// password visibility toggle, birth-date picker, and a loading state.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.tipCoach, this.submitDelay});

  /// Injectable so tests can use a zero-delay tip coach.
  final TipCoach? tipCoach;

  /// How long the "brewing" spinner shows before navigating (default 2 s).
  final Duration? submitDelay;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

enum TipStatus { idle, loading, success, error }

class _SignupScreenState extends State<SignupScreen> {
  // 🔑 The Global Key - acts like a remote control for the form
  final _formKey = GlobalKey<FormState>();

  // 📝 Controllers to track what the user types
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  // 🧪 Potion state
  bool _obscurePassword = true; // true = dots, false = letters
  DateTime? _birthDate;
  bool _submitting = false;

  // 💡 Task A state from Activity 10 (kept separate from the form)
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
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2008),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(), // no future birthdays!
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _dateController.text = '${picked.month}/${picked.day}/${picked.year}';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true); // potion starts brewing

    await Future.delayed(widget.submitDelay ?? const Duration(seconds: 2));

    if (!mounted) return; // guest may have left the lab

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SuccessScreen(userName: _nameController.text.trim()),
      ),
    );
  }

  Future<void> _getTip() async {
    setState(() {
      _tipStatus = TipStatus.loading;
      _tipError = null;
    });
    try {
      // Only the fixed category goes in. No name, email, password or date.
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('The Enchanted Signup Lab'),
        backgroundColor: const Color(0xFF2E1065),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text('🧪', style: TextStyle(fontSize: 48)),
              const Text(
                'Sign the Guest Book',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // 👤 Name Field (Activity 10 validator, unchanged)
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

              // 📧 Email Field (Activity 10 validator, unchanged)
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

              // 🔒 Password Field — Potion A: visibility toggle
              TextFormField(
                key: const Key('passwordField'),
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    key: const Key('eyeToggle'),
                    tooltip:
                        _obscurePassword ? 'Show password' : 'Hide password',
                    icon: Icon(_obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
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
              const SizedBox(height: 16),

              // 🎂 Potion B: birth-date picker
              TextFormField(
                key: const Key('birthDateField'),
                controller: _dateController,
                readOnly: true, // taps open the picker, not the keyboard
                decoration: const InputDecoration(
                  labelText: 'Birth Date',
                  prefixIcon: Icon(Icons.cake),
                  border: OutlineInputBorder(),
                ),
                validator: (_) =>
                    _birthDate == null ? 'Pick your birth date' : null,
                onTap: _pickBirthDate,
              ),
              const SizedBox(height: 24),

              // ⏳ Potion C: loading state, button disabled while brewing
              ElevatedButton(
                key: const Key('joinButton'),
                onPressed: _submitting ? null : _submit, // null = disabled
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Join the Mansion',
                        style: TextStyle(fontSize: 18)),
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

  // 💡 Activity 10 Task A: Local AI Signup Coach simulation
  Widget _buildTipCard() {
    final loading = _tipStatus == TipStatus.loading;
    return Card(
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
            if (loading)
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
            FilledButton.icon(
              onPressed: loading ? null : _getTip,
              icon: Icon(_tipStatus == TipStatus.error
                  ? Icons.refresh
                  : Icons.lightbulb_outline),
              label: Text(
                  _tipStatus == TipStatus.error ? 'Retry' : 'Get a signup tip'),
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
