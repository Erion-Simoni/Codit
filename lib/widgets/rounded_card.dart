import 'package:flutter/material.dart';

class RoundedCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? accentColor;

  const RoundedCard(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      this.onTap,
      this.backgroundColor,
      this.accentColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveAccent = accentColor ?? theme.primaryColor;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      elevation: 2,
      color: backgroundColor ?? const Color(0xFF2E4A6F), // Dark blue card
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: ListTile(
          leading: Container(
            decoration: BoxDecoration(
              color: effectiveAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 32, color: effectiveAccent),
          ),
          title: Text(title,
              style: const TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 18,
                color: Colors.white,
                fontFamily: 'JetBrains Mono',
              )),
          subtitle: Text(
            subtitle, 
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFB8C5D6),
            )
          ),
          trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFB8C5D6)),
          onTap: onTap,
        ),
      ),
    );
  }
}
