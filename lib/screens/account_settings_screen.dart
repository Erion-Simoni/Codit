import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../core/theme.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<UserProvider>(context, listen: false).user;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _nameController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    setState(() {
      _hasChanges = _nameController.text != user?.displayName;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.updateUser(displayName: _nameController.text);
    setState(() => _hasChanges = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Change Password',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPasswordField('Current Password', currentPasswordController),
            const SizedBox(height: 12),
            _buildPasswordField('New Password', newPasswordController),
            const SizedBox(height: 12),
            _buildPasswordField(
                'Confirm New Password', confirmPasswordController),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: kGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text !=
                  confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Passwords do not match'),
                      backgroundColor: Colors.red),
                );
                return;
              }
              if (newPasswordController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Password must be at least 6 characters'),
                      backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Password changed successfully!'),
                    backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showConnectedAccountsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Connected Accounts',
            style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildConnectedAccountTile('Google', Icons.g_mobiledata, true),
            Divider(color: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white24),
            _buildConnectedAccountTile('GitHub', Icons.code, false),
            Divider(color: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white24),
            _buildConnectedAccountTile('LinkedIn', Icons.business, false),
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

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: const Text('Delete Account',
            style: TextStyle(color: Colors.redAccent)),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone. All your progress and data will be permanently lost.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: kGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // In a real app, this would delete the account
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Account deletion requested. Check your email to confirm.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return TextField(
      controller: controller,
      obscureText: true,
      style: TextStyle(color: isLight ? Colors.black87 : Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isLight ? Colors.black54 : kGrey),
        filled: true,
        fillColor: isLight ? Colors.grey[100] : Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildConnectedAccountTile(
      String name, IconData icon, bool isConnected) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return ListTile(
      leading: Icon(icon, color: isLight ? Colors.black87 : Colors.white),
      title: Text(name, style: TextStyle(color: isLight ? Colors.black87 : Colors.white)),
      trailing: TextButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(isConnected
                    ? 'Disconnecting $name...'
                    : 'Connecting $name...')),
          );
        },
        child: Text(
          isConnected ? 'Disconnect' : 'Connect',
          style: TextStyle(color: isConnected ? Colors.redAccent : kPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Account Settings'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // --- AVATAR SECTION ---
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: kPrimary.withOpacity(0.2),
                    child: Text(
                      _nameController.text.isNotEmpty
                          ? _nameController.text.substring(0, 1).toUpperCase()
                          : '?',
                      style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.light
                              ? Colors.black54
                              : Colors.white70,
                          fontSize: 40,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Photo upload coming soon!')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // --- INPUT FIELDS ---
            _buildInputField(
                'Display Name', _nameController, Icons.person_outline),
            const SizedBox(height: 20),
            _buildInputField(
                'Email Address', _emailController, Icons.email_outlined,
                enabled: false),
            const SizedBox(height: 32),

            // --- ACTIONS ---
            _buildActionTile('Change Password', Icons.lock_outline,
                _showChangePasswordDialog),
            _buildActionTile(
                'Connected Accounts', Icons.link, _showConnectedAccountsDialog),
            _buildActionTile('Delete Account', Icons.delete_outline,
                _showDeleteAccountDialog,
                color: Colors.redAccent),

            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _hasChanges ? _saveChanges : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  disabledBackgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Changes',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
      String label, TextEditingController controller, IconData icon,
      {bool enabled = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 13,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black87
                  : Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                size: 20),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white.withOpacity(0.05)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap,
      {Color color = Colors.white}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: (color == Colors.white && Theme.of(context).brightness == Brightness.light ? Colors.black87 : color).withOpacity(0.7), size: 22),
      title: Text(
        title,
        style: TextStyle(
            color: color == Colors.white && Theme.of(context).brightness == Brightness.light 
                ? Colors.black87 : color,
            fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: Icon(Icons.chevron_right,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
    );
  }
}
