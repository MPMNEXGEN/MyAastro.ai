import 'package:flutter/material.dart';

import 'admin_pricing_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Account settings',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          const ListTile(
            leading: Icon(Icons.person_outline_rounded),
            title: Text('Profile'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.language_rounded),
            title: Text('Language'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_none_rounded),
            title: Text('Notifications'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.security_rounded),
            title: Text('Privacy & Security'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.account_balance_wallet_rounded),
            title: Text('Payment account'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: const Icon(Icons.price_change_outlined),
            title: const Text('Facilities & price chart'),
            subtitle: const Text('Admin only'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminPricingScreen()),
            ),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.logout_rounded),
            title: Text('Logout'),
          ),
        ],
      ),
    );
  }
}
