import 'package:flutter/material.dart';
import 'code_compiler_visual.dart';

class LessonContentViewer extends StatelessWidget {
  final String content;

  const LessonContentViewer({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final parts = _parseContent(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        if (part.isCode) {
          return _buildCodeBlock(part.content, part.language);
        } else {
          return _buildTextBlock(part.content);
        }
      }).toList(),
    );
  }

  List<_ContentPart> _parseContent(String content) {
    final parts = <_ContentPart>[];
    
    // Support all coding languages in the regex with extremely flexible detection
    final codeBlockRegex = RegExp(
        r'```[ \t\r\n]*(python|javascript|js|c|cpp|c\+\+|html|css|java|rust|go|swift).*?[\r\n]+(.*?)```',
        dotAll: true,
        caseSensitive: false);

    var lastMatchEnd = 0;
    for (final match in codeBlockRegex.allMatches(content)) {
      if (match.start > lastMatchEnd) {
        final text = content.substring(lastMatchEnd, match.start).trim();
        if (text.isNotEmpty) {
          parts.add(_ContentPart(text, false));
        }
      }

      final language = match.group(1)?.toLowerCase() ?? 'python';
      final code = match.group(2)?.trim() ?? '';
      if (code.isNotEmpty) {
        parts.add(_ContentPart(code, true, language));
      }

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < content.length) {
      final text = content.substring(lastMatchEnd).trim();
      if (text.isNotEmpty) {
        parts.add(_ContentPart(text, false));
      }
    }

    if (parts.isEmpty && content.trim().isNotEmpty) {
      parts.add(_ContentPart(content.trim(), false));
    }

    return parts;
  }

  Widget _buildCodeBlock(String code, [String language = 'python']) {
    return CodeCompilerVisual(code: code, language: language);
  }

  Widget _buildTextBlock(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Builder(
        builder: (context) {
          return Text(
            text,
            style: TextStyle(
              fontSize: 16.5,
              height: 1.75,
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.1,
            ),
          );
        }
      ),
    );
  }
}

class _ContentPart {
  final String content;
  final bool isCode;
  final String language;

  _ContentPart(this.content, this.isCode, [this.language = 'python']);
}
