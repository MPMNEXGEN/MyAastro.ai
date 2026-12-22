import 'package:flutter/material.dart';

class KycScreen extends StatelessWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Verification'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Client Account Verification', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: 'Full name',
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: 'PAN / Aadhaar / Passport number',
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: 'Bank account holder name',
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              labelText: 'Bank account / IFSC',
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Upload proof documents', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const ListTile(
            leading: Icon(Icons.upload_file_rounded),
            title: Text('Aadhaar front and back'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.upload_file_rounded),
            title: Text('PAN card'),
            trailing: Icon(Icons.chevron_right),
          ),
          const ListTile(
            leading: Icon(Icons.upload_file_rounded),
            title: Text('Bank proof / passbook'),
            trailing: Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: true,
            onChanged: (_) {},
            title: const Text('I confirm all details are accurate and payments will be credited to my account directly.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {},
            child: const Text('Submit KYC'),
          ),
        ],
      ),
    );
  }
}
