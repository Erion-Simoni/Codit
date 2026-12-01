import 'package:flutter/material.dart';

class CodeCompilerEditor extends StatelessWidget {
  final TextEditingController controller;
  final String language;
  final ValueChanged<String>? onChanged;

  const CodeCompilerEditor({
    super.key,
    required this.controller,
    required this.language,
    this.onChanged,
  });

  String _getDisplayLanguage(String lang) {
    switch (lang.toLowerCase()) {
      case 'js':
      case 'javascript':
        return 'JAVASCRIPT';
      case 'python':
        return 'PYTHON';
      case 'c':
        return 'C';
      case 'cpp':
      case 'c++':
        return 'C++';
      case 'html':
        return 'HTML';
      case 'css':
        return 'CSS';
      case 'java':
        return 'JAVA';
      case 'rust':
        return 'RUST';
      case 'go':
        return 'GO';
      case 'swift':
        return 'SWIFT';
      case 'php':
        return 'PHP';
      default:
        return lang.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF282c34),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF282c34).withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header bar with dots and language badge ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF162B45),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  _dot(const Color(0xFFFF5F56)),
                  const SizedBox(width: 6),
                  _dot(const Color(0xFFFFBD2E)),
                  const SizedBox(width: 6),
                  _dot(const Color(0xFF27C93F)),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E4A6F),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getDisplayLanguage(language),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontFamily: 'JetBrains Mono',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Editable code area ──
            Container(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: controller,
                maxLines: null,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13.5,
                  height: 1.5,
                  color: Colors.white,
                ),
                decoration: const InputDecoration.collapsed(
                  hintText: 'Write your code here...',
                  hintStyle: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13.5,
                    color: Colors.white24,
                  ),
                ),
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
