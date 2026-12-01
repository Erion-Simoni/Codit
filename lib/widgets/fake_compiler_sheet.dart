import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

class FakeCompilerSheet {
  static Future<void> show({
    required BuildContext context,
    required String language,
    required bool success,
    String? headline,
    String? details,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FakeCompilerPanel(
        language: language,
        success: success,
        headline: headline,
        details: details,
      ),
    );
  }
}

class _FakeCompilerPanel extends StatefulWidget {
  final String language;
  final bool success;
  final String? headline;
  final String? details;

  const _FakeCompilerPanel({
    required this.language,
    required this.success,
    this.headline,
    this.details,
  });

  @override
  State<_FakeCompilerPanel> createState() => _FakeCompilerPanelState();
}

class _FakeCompilerPanelState extends State<_FakeCompilerPanel> {
  final List<String> _lines = [];
  Timer? _timer;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    final script = _makeScript(widget.language, widget.success);
    _timer = Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted) return;
      if (_i >= script.length) {
        t.cancel();
        return;
      }
      setState(() {
        _lines.add(script[_i]);
        _i++;
      });
    });
  }

  List<String> _makeScript(String language, bool ok) {
    final lang = language.toLowerCase().trim();
    final rand = Random();
    final ms = 120 + rand.nextInt(320);

    final header = <String>[
      r'$ codit run',
      'Target: ${lang.isEmpty ? "project" : lang}',
      'Resolving dependencies... (${20 + rand.nextInt(80)} ms)',
      'Compiling... (${ms} ms)',
      'Linking... (${40 + rand.nextInt(120)} ms)',
    ];

    final result = ok
        ? <String>[
            '✅ Build succeeded',
            'Running tests... (skipped)',
            'Program output:',
            widget.headline ?? 'All checks passed.',
          ]
        : <String>[
            '❌ Build failed',
            'error: output mismatch',
            widget.details ?? 'Hint: compare your output with the expected output.',
          ];

    return [...header, ...result];
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.62;
    final isOk = widget.success;
    final border = isOk ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1220),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          border: Border(top: BorderSide(color: border.withOpacity(0.6), width: 2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: border.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border.withOpacity(0.35)),
                    ),
                    child: Icon(
                      isOk ? Icons.check_circle_rounded : Icons.error_rounded,
                      color: border,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isOk ? 'Run succeeded' : 'Run failed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFF1F2A3B)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in _lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          line,
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            color: _colorForLine(line),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    if (_timer?.isActive == true)
                      const Text(
                        '▌',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorForLine(String line) {
    final l = line.toLowerCase();
    if (l.startsWith(r'$')) return const Color(0xFF93C5FD);
    if (l.contains('✅') || l.contains('succeeded')) return const Color(0xFF34D399);
    if (l.contains('❌') || l.contains('failed') || l.startsWith('error')) return const Color(0xFFF87171);
    if (l.contains('compiling') || l.contains('linking')) return const Color(0xFFFBBF24);
    return Colors.white70;
  }
}

