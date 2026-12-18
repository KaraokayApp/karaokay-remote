import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/utils/responsive.dart';
import '../../viewmodels/settings_viewmodel.dart';
import 'qr_scanner_view.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  void _showPasteIdDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Input Karaoke Unique ID'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter or paste your Karaoke Unique ID below:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'e.g. 4fAqPQ1texRsUInNe0mp8AtUQPz2',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste_rounded),
                  tooltip: 'Paste from clipboard',
                  onPressed: () async {
                    final data = await Clipboard.getData(Clipboard.kTextPlain);
                    if (data?.text != null) {
                      controller.text = data!.text!.trim();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final id = controller.text.trim();
              if (id.isEmpty) return;
              Navigator.pop(ctx);
              final vm = context.read<SettingsViewModel>();
              final connected = await vm.connectKaraoke(id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    connected
                        ? 'Connected to Karaoke ID!'
                        : (vm.pairingError ?? 'Connection failed.'),
                  ),
                ),
              );
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  Future<void> _openQrScanner(BuildContext context) async {
    final scannedId = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerView()),
    );

    if (scannedId != null && scannedId.isNotEmpty && context.mounted) {
      final vm = context.read<SettingsViewModel>();
      final connected = await vm.connectKaraoke(scannedId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            connected
                ? 'Scanned & Connected Karaoke ID: $scannedId'
                : (vm.pairingError ?? 'Connection failed.'),
          ),
        ),
      );
    }
  }

  void _showDeleteKaraokeIdConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Karaoke ID?'),
        content: const Text(
          'Are you sure you want to delete this karaoke ID? You are not able to reserve a song again if you delete this ID. Unless you insert this ID or another karaoke ID.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<SettingsViewModel>().disconnectKaraoke();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Karaoke ID deleted.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<SettingsViewModel>().deleteAccount();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deleted successfully.')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsViewModel>(
        builder: (context, vm, child) {
          return ResponsiveContentContainer(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // Account Header Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                          child: Icon(
                            vm.isSignedIn ? Icons.person_rounded : Icons.person_outline_rounded,
                            size: 32,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vm.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                vm.isSignedIn
                                    ? (vm.userEmail ?? 'Google Account')
                                    : 'Guest Account',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? const Color(0xFFA0A0B2) : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!vm.isSignedIn)
                          OutlinedButton.icon(
                            onPressed: () => vm.signInWithGoogle(),
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: const Text('Sign In'),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Connect to Karaoke Section
                const _SettingsHeader(title: 'Connect to Karaoke'),
                if (!vm.isConnectedToKaraoke) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Connect your app to a Karaoke Machine by inputting or scanning your Unique ID.',
                            style: TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showPasteIdDialog(context),
                                  icon: const Icon(Icons.paste_rounded, size: 18),
                                  label: const Text('Paste Unique ID'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _openQrScanner(context),
                                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                                  label: const Text('Scan QR Code'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.secondary,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Connected State Card (2 buttons gone, displaying Unique ID + Delete button)
                  Card(
                    color: isDark
                        ? const Color(0xFF1E2E24)
                        : const Color(0xFFE8F5E9),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.green,
                            size: 32,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Connected Karaoke ID',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                SelectableText(
                                  vm.karaokeId ?? '',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const _RemoteNameField(),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            color: Colors.redAccent,
                            tooltip: 'Delete Karaoke ID',
                            onPressed: () => _showDeleteKaraokeIdConfirmation(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                // Settings Group: App Preferences & Actions
                const _SettingsHeader(title: 'App Features'),
                _SettingsTile(
                  icon: Icons.share_rounded,
                  title: 'Share App',
                  subtitle: 'Invite friends to join karaoke remote',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sharing app link...')),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.star_rate_rounded,
                  title: 'Review App',
                  subtitle: 'Rate us on the App Store / Play Store',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening review dialog...')),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  title: 'Privacy Policy',
                  subtitle: 'Read our privacy policy & terms',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening Privacy Policy...')),
                    );
                  },
                ),

                const SizedBox(height: 16),
                const _SettingsHeader(title: 'Account Actions'),
                if (vm.isSignedIn) ...[
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    iconColor: Colors.orangeAccent,
                    onTap: () => vm.logout(),
                  ),
                ],
                _SettingsTile(
                  icon: Icons.delete_forever_rounded,
                  title: 'Delete Account',
                  iconColor: Colors.redAccent,
                  onTap: () => _showDeleteAccountConfirmation(context),
                ),

                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'Karaoke Remote v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  final String title;

  const _SettingsHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _RemoteNameField extends StatefulWidget {
  const _RemoteNameField();

  @override
  State<_RemoteNameField> createState() => _RemoteNameFieldState();
}

class _RemoteNameFieldState extends State<_RemoteNameField> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final vm = context.read<SettingsViewModel>();
    _controller = TextEditingController(
      text: vm.userName == 'Remote User' ? '' : vm.userName,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: const InputDecoration(
        labelText: 'Remote name',
        hintText: 'Shown to the host',
        isDense: true,
        border: OutlineInputBorder(),
      ),
      onChanged: (value) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 500), () {
          context.read<SettingsViewModel>().updateRemoteName(value);
        });
      },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? theme.colorScheme.primary,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(fontSize: 13))
            : null,
        trailing: const Icon(Icons.chevron_right_rounded, size: 20),
        onTap: onTap,
      ),
    );
  }
}
