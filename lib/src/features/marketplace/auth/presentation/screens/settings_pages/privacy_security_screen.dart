import 'package:flutter/material.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Privacy & Security')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.lock), title: Text('Change Password')),
          ListTile(leading: Icon(Icons.verified_user), title: Text('Two-Step Verification')),
          ListTile(leading: Icon(Icons.devices), title: Text('Logged-in Devices')),
          ListTile(leading: Icon(Icons.shield), title: Text('Account Security')),
        ],
      ),
    );
  }
}
