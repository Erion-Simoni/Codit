import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class ProjectHtmlPreview extends StatelessWidget {
  final String htmlDocument;
  final double height;

  const ProjectHtmlPreview({
    super.key,
    required this.htmlDocument,
    this.height = 360,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return _fallback(context, 'Live preview is not available on Flutter Web.');
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: InAppWebView(
          initialData: InAppWebViewInitialData(
            data: htmlDocument,
            mimeType: 'text/html',
            encoding: 'utf8',
            baseUrl: WebUri('https://localhost/'),
          ),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            supportZoom: true,
          ),
        ),
      ),
    );
  }

  Widget _fallback(BuildContext context, String message) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha((0.5 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor.withAlpha((0.2 * 255).round())),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

