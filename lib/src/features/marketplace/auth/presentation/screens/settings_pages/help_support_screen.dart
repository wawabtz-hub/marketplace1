import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.help), title: Text('Help Center')),
          ListTile(leading: Icon(Icons.chat), title: Text('Contact Support')),
          ListTile(leading: Icon(Icons.bug_report), title: Text('Report a Problem')),
          ListTile(leading: Icon(Icons.info), title: Text('App Guide')),
        ],
      ),
    );
  }
}
