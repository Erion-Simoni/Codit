import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Help Center'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSearchBox(context),
            const SizedBox(height: 32),
            _buildSectionHeader(context, 'FREQUENTLY ASKED QUESTIONS'),
            _buildFAQTile(context, 'How do I reset my progress?',
                'You can reset individual course progress from the course settings menu inside the specific course screen.'),
            _buildFAQTile(context, 'How to earn certificates?',
                'Complete all lessons and pass the final quiz with at least 80% score.'),
            _buildFAQTile(context, 'Can I learn offline?',
                'Yes, premium members can download lessons for offline viewing.'),
            const SizedBox(height: 40),
            _buildContactSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search for articles...',
        hintStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        prefixIcon: Icon(Icons.search,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2),
        ),
      ),
    );
  }

  Widget _buildFAQTile(BuildContext context, String question, String answer) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return ExpansionTile(
      title: Text(question,
          style: TextStyle(
              color: isLight ? Colors.black87 : Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer,
              style: TextStyle(
                  color: isLight
                      ? Colors.black87
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 14)),
        ),
      ],
      iconColor: Theme.of(context).colorScheme.primary,
      collapsedIconColor:
          Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kPrimary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(Icons.support_agent,
              color: Theme.of(context).colorScheme.primary, size: 48),
          const SizedBox(height: 16),
          Text('Still need help?',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black87
                      : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Our support team is available 24/7 to assist you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black54
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 14)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final Uri emailLaunchUri = Uri(
                  scheme: 'mailto',
                  path: 'support@node.com',
                  query: 'subject=Support Request',
                );
                if (await canLaunchUrl(emailLaunchUri)) {
                  await launchUrl(emailLaunchUri);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Contact Support'),
            ),
          ),
        ],
      ),
    );
  }
}
