import 'package:flutter/material.dart';

class LocationSettingsScreen extends StatelessWidget {
  const LocationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.my_location), title: Text('Use Current Location')),
          ListTile(leading: Icon(Icons.public), title: Text('Country & Region')),
          ListTile(leading: Icon(Icons.map), title: Text('Delivery Location')),
        ],
      ),
    );
  }
}
