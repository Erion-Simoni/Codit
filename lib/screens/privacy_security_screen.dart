import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/settings_provider.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  void _showTwoFactorDialog(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isEnabled = settings.twoFactorEnabled;
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.security, color: Theme.of(context).colorScheme.primary, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    isEnabled
                        ? 'Disable 2FA?'
                        : 'Enable Two-Factor Authentication',
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEnabled
                        ? 'Disabling 2FA will make your account less secure. Are you sure?'
                        : 'Secure your account with an additional layer of protection.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  if (!isEnabled) ...[
                    _build2FAMethod(context, Icons.message, 'SMS', '+1 ••• ••• 1234'),
                    const SizedBox(height: 12),
                    _build2FAMethod(context, Icons.email, 'Email', 'n•••@email.com'),
                    const SizedBox(height: 12),
                    _build2FAMethod(context, Icons.apps, 'Authenticator App',
                        'Google Authenticator'),
                    const SizedBox(height: 24),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kGrey,
                            side: BorderSide(color: kGrey.withOpacity(0.3)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            settings.setTwoFactorEnabled(!isEnabled);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(!isEnabled
                                    ? '2FA enabled successfully'
                                    : '2FA disabled'),
                                backgroundColor: !isEnabled
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isEnabled ? Colors.redAccent : kPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(isEnabled ? 'Disable' : 'Enable'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _build2FAMethod(BuildContext context, IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: kPrimary),
      title: Text(title, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
      subtitle:
          Text(subtitle, style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: kGrey),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Setting up $title...')),
        );
      },
      tileColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  void _showDevicesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title:
            Text('Manage Devices', style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDeviceTile(context, 'iPhone 15 Pro', 'Current device • iOS 17',
                Icons.phone_iphone, true),
            Divider(color: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white24),
            _buildDeviceTile(context, 'MacBook Pro', 'Last active: 2 hours ago',
                Icons.laptop_mac, false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(color: kPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceTile(
      BuildContext context, String name, String status, IconData icon, bool isCurrent) {
    return ListTile(
      leading: Icon(icon, color: isCurrent ? kPrimary : kGrey),
      title: Text(name, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
      subtitle: Text(status, style: TextStyle(
          color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          fontSize: 12)),
      trailing: isCurrent
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: kPrimary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('This Device',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 10)),
            )
          : TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: Theme.of(context).cardColor,
                    title: const Text('Log Out Device?',
                        style: TextStyle(color: Colors.white)),
                    content: Text('This will log out $name from your account.',
                        style: const TextStyle(color: kGrey)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel',
                            style: TextStyle(color: kGrey)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('$name has been logged out')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent),
                        child: const Text('Log Out'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Log Out',
                  style: TextStyle(color: Colors.redAccent, fontSize: 12)),
            ),
    );
  }

  void _showLoginHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final logins = [
          {
            'device': 'iPhone 15 Pro',
            'location': 'New York, USA',
            'time': 'Just now',
            'icon': Icons.phone_iphone
          },
          {
            'device': 'MacBook Pro',
            'location': 'New York, USA',
            'time': '2 hours ago',
            'icon': Icons.laptop_mac
          },
          {
            'device': 'iPhone 15 Pro',
            'location': 'Boston, USA',
            'time': 'Yesterday',
            'icon': Icons.phone_iphone
          },
          {
            'device': 'Chrome on Windows',
            'location': 'New York, USA',
            'time': '3 days ago',
            'icon': Icons.computer
          },
        ];
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Login History',
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ...logins.map((login) => _buildLoginHistoryTile(context, login)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoginHistoryTile(BuildContext context, Map<String, dynamic> login) {
    return ListTile(
      leading: Icon(login['icon'] as IconData, color: kPrimary),
      title: Text(login['device'] as String,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
      subtitle: Text('${login['location']} • ${login['time']}',
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
    );
  }

  void _launchPrivacyPolicy(BuildContext context) async {
    final Uri url = Uri.parse('https://example.com/privacy');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open privacy policy')),
        );
      }
    }
  }

  void _launchTermsOfService(BuildContext context) async {
    final Uri url = Uri.parse('https://example.com/terms');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open terms of service')),
        );
      }
    }
  }

  void _showDownloadDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Download Your Data',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Text(
          'We\'ll prepare a copy of your data including:\n\n• Profile information\n• Course progress\n• Certificates\n• Activity history\n\nThis may take up to 24 hours.',
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: kGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Data export requested. Check your email in 24 hours.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            child: const Text('Request Export'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Delete Account',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.redAccent)),
        content: Text(
          'This will permanently delete:\n\n• Your profile\n• All progress\n• Certificates\n• Purchase history\n\nThis action cannot be undone.',
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: kGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Account deletion requested. Check your email to confirm.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Privacy & Security'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildCategory(context, 'SECURITY'),
          _buildLinkTile(
            context,
            Icons.vpn_key_outlined,
            'Two-Factor Authentication',
            settings.twoFactorEnabled ? 'On' : 'Off',
            () => _showTwoFactorDialog(context, settings),
            trailingColor: settings.twoFactorEnabled ? Colors.green : null,
          ),
          _buildLinkTile(context, Icons.devices_outlined, 'Manage Devices',
              '2 active devices', () => _showDevicesDialog(context)),
          _buildLinkTile(
              context, Icons.history, 'Login History', null, () => _showLoginHistory(context)),
          const SizedBox(height: 24),
          _buildCategory(context, 'PRIVACY'),
          _buildToggleTile(
            context,
            Icons.visibility_off_outlined,
            'Private Profile',
            'Hide your progress from others',
            settings.privateProfile,
            (val) => settings.setPrivateProfile(val),
          ),
          _buildToggleTile(
            context,
            Icons.online_prediction,
            'Activity Status',
            'Show when you\'re active',
            settings.activityStatus,
            (val) => settings.setActivityStatus(val),
          ),
          _buildLinkTile(context, Icons.description_outlined, 'Privacy Policy', null,
              () => _launchPrivacyPolicy(context)),
          _buildLinkTile(context, Icons.gavel_outlined, 'Terms of Service', null,
              () => _launchTermsOfService(context)),
          _buildLinkTile(context, Icons.data_usage_outlined, 'Download My Data', null,
              () => _showDownloadDataDialog(context)),
          const SizedBox(height: 32),
          TextButton(
            onPressed: () => _showDeleteAccountDialog(context),
            child: Text('Delete Account',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.redAccent,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : kGrey.withOpacity(0.6),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildLinkTile(
      BuildContext context, IconData icon, String title, String? trailingText, VoidCallback onTap,
      {Color? trailingColor}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
      ),
      title: Text(title,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText,
                style: TextStyle(
                    color: trailingColor ?? kGrey,
                    fontSize: 13,
                    fontWeight:
                        trailingColor != null ? FontWeight.bold : null)),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), size: 18),
        ],
      ),
    );
  }

  Widget _buildToggleTile(BuildContext context, IconData icon, String title, String subtitle,
      bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
      ),
      title: Text(title,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
      subtitle:
          Text(subtitle, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 11)),
      trailing: Switch.adaptive(
          value: value, onChanged: onChanged, activeColor: kPrimary),
    );
  }
}

