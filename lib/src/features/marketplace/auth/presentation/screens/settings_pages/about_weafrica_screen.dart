import 'package:flutter/material.dart';

class AboutWeAfricaScreen extends StatelessWidget {
  const AboutWeAfricaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('About WeAfrica')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'WeAfrica Marketplace connects buyers, sellers, jobs, services, drivers, and businesses across Africa.',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
