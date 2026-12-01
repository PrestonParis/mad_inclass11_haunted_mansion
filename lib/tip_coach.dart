/// Local "AI Signup Coach" simulation (Task A).
///
/// Everything here runs on-device. There is no network request, no AI model,
/// and no server. Tips are preset demo content stored in this file and are
/// chosen only by a fixed category, never by anything the user typed.
library;

/// The one fixed category this app asks for.
const String kTipCategory = 'password_help';

/// Preset demo tips, keyed by category. Each tip is plain text, <= 240 chars.
const Map<String, List<String>> kPresetTips = {
  'password_help': [
    'Use a passphrase: three or four unrelated words are easier to remember '
        'and harder to guess than one short word.',
    'Do not reuse a password from another site. If that site leaks, your '
        'Pet Pals account stays safe.',
    'Longer beats fancier. Each extra character adds more protection than '
        'swapping a letter for a symbol.',
    'A password manager can create and remember strong passwords for you, so '
        'you only need to remember one.',
  ],
};

class TipUnavailableException implements Exception {
  const TipUnavailableException(this.message);
  final String message;
  @override
  String toString() => message;
}

class TipCoach {
  TipCoach({
    this.tips = kPresetTips,
    this.delay = const Duration(milliseconds: 900),
  });

  final Map<String, List<String>> tips;
  final Duration delay;
  int _next = 0;

  static const int maxLength = 240;

  /// Returns the next preset tip for [category], in a fixed rotating order.
  ///
  /// Takes only a category name, so form values cannot reach this feature.
  /// When [simulateFailure] is true, throws the same error a missing or
  /// unreadable tip set would, so the error/retry UI can be demonstrated.
  Future<String> getTip(String category, {bool simulateFailure = false}) async {
    await Future<void>.delayed(delay);
    final list = tips[category];
    if (simulateFailure || list == null || list.isEmpty) {
      throw const TipUnavailableException(
          'Tip data could not be loaded on this device.');
    }
    final tip = list[_next % list.length];
    _next++;
    return tip.length <= maxLength ? tip : tip.substring(0, maxLength);
  }
}
