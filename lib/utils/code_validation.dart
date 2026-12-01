/// Validates learner-submitted code for interactive project steps.
class CodeValidation {
  CodeValidation._();

  static int nonWhitespaceLength(String code) {
    return code.replaceAll(RegExp(r'\s+'), '').length;
  }

  static String normalize(String code) {
    var s = code.replaceAll('\r\n', '\n').trim();
    final lines = s.split('\n').map((l) => l.trimRight()).toList();
    s = lines.join('\n');
    while (s.contains('\n\n\n')) {
      s = s.replaceAll('\n\n\n', '\n\n');
    }
    return s.trim();
  }

  static bool matchesNormalizedExact(String user, String solution) {
    return normalize(user) == normalize(solution);
  }

  static bool containsAllSubstrings(String user, List<String> fragments) {
    final lower = user.toLowerCase();
    for (final f in fragments) {
      final fragment = f.trim();
      if (fragment.isEmpty) continue;
      if (!lower.contains(fragment.toLowerCase())) return false;
    }
    return true;
  }

  /// Creates a “fill-the-gaps” starter from a full solution snippet.
  /// Keeps keywords/tags but blanks identifiers/literals so learners must type.
  static String skeletonize(String solution, {required String languageHint}) {
    final hint = languageHint.toLowerCase();

    // HTML: keep tags, blank attribute values and long text.
    if (hint == 'html') {
      var s = solution;
      s = s.replaceAll(RegExp(r'="[^"]*"'), '="___"');
      s = s.replaceAll(RegExp(r">[^<\n]{6,}<"), '>___<');
      return s;
    }

    // CSS: blank hex colors and long identifiers.
    if (hint == 'css') {
      var s = solution;
      s = s.replaceAll(RegExp(r'#[0-9a-fA-F]{3,8}\b'), '#___');
      s = s.replaceAll(RegExp(r'\b[a-zA-Z_][a-zA-Z0-9_-]{4,}\b'), '___');
      return s;
    }

    // Python/JS: replace longer identifiers and string literals.
    var s = solution;
    // Keep this simple and safe for Dart RegExp (no backrefs).
    // Replace typical single-line string literals.
    s = s.replaceAll(RegExp(r'"[^"\n]*"'), '"___"');
    s = s.replaceAll(RegExp(r"'[^'\n]*'"), "'___'");
    s = s.replaceAll(RegExp(r'\b[A-Za-z_][A-Za-z0-9_]{4,}\b'), '___');
    return s;
  }

  /// Auto-generates a small set of required fragments from the solution.
  /// This is intentionally forgiving but still forces the learner to produce structure.
  static List<String> autoRequiredSubstrings(String solution, {required String languageHint}) {
    final hint = languageHint.toLowerCase();
    final s = normalize(solution);
    final out = <String>[];

    void addIfPresent(String fragment) {
      if (out.length >= 6) return;
      if (fragment.trim().isEmpty) return;
      if (s.toLowerCase().contains(fragment.toLowerCase()) && !out.contains(fragment)) {
        out.add(fragment);
      }
    }

    if (hint == 'python') {
      addIfPresent('import ');
      addIfPresent('def ');
      addIfPresent('return');
      addIfPresent('__name__');
      addIfPresent('if ');
      addIfPresent('while ');
    } else if (hint == 'html') {
      addIfPresent('<!DOCTYPE');
      addIfPresent('<html');
      addIfPresent('<head');
      addIfPresent('<body');
      addIfPresent('<main');
      addIfPresent('<footer');
    } else if (hint == 'javascript') {
      addIfPresent('function');
      addIfPresent('const ');
      addIfPresent('let ');
      addIfPresent('return');
      addIfPresent('if ');
      addIfPresent('for ');
    } else {
      // Generic fallback
      addIfPresent('if ');
      addIfPresent('return');
    }

    // If still empty, take up to 3 short lines as fragments.
    if (out.isEmpty) {
      for (final line in s.split('\n')) {
        final t = line.trim();
        if (t.isEmpty) continue;
        if (t.length > 48) continue;
        out.add(t);
        if (out.length >= 3) break;
      }
    }

    return out;
  }

  /// “Good enough” auto-check:
  /// - must contain key fragments derived from solution
  /// - must be reasonably complete vs solution length
  static bool autoValidate({
    required String user,
    required String solution,
    required String languageHint,
  }) {
    final required = autoRequiredSubstrings(solution, languageHint: languageHint);
    if (!containsAllSubstrings(user, required)) return false;

    final userLen = nonWhitespaceLength(user);
    final solLen = nonWhitespaceLength(solution);
    if (solLen <= 0) return userLen > 0;

    // Require at least half the solution “density” to discourage empty passes.
    return userLen >= (solLen * 0.5).round();
  }
}

