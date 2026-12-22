import 'package:flutter/material.dart';

import 'admin_pricing_screen.dart';
import 'kyc_screen.dart';
import 'settings_screen.dart';

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF2D1B4E)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 24, child: Icon(Icons.person)),
                SizedBox(height: 10),
                Text('Aanya Sharma',
                    style: TextStyle(color: Colors.white, fontSize: 20)),
                Text('Premium Member', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(
              leading: const Icon(Icons.family_restroom),
              title: const Text('Family Profiles'),
              onTap: () {}),
          ListTile(
              leading: const Icon(Icons.subscriptions),
              title: const Text('Subscription'),
              onTap: () {}),
          ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              onTap: () {}),
          ListTile(
            leading: const Icon(Icons.verified_user_rounded),
            title: const Text('KYC Verification'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const KycScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.price_change_outlined),
            title: const Text('Admin settings'),
            subtitle: const Text('Facilities, pricing & payout profile'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminPricingScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
              leading: const Icon(Icons.delete_forever),
              title: const Text('Delete account'),
              onTap: () {}),
        ],
      ),
    );
  }
}
