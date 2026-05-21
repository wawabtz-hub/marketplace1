import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LocationSettingsScreen extends StatefulWidget {
  const LocationSettingsScreen({super.key});

  @override
  State<LocationSettingsScreen> createState() => _LocationSettingsScreenState();
}

class _LocationSettingsScreenState extends State<LocationSettingsScreen> {
  String selectedCity = 'Lilongwe';

  final cities = const [
    'Lilongwe',
    'Blantyre',
    'Mzuzu',
    'Zomba',
    'Mangochi',
    'Kasungu',
    'Salima',
    'Dedza',
    'Karonga',
    'Mzimba',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Location Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Choose your marketplace location',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('WeAfrica will show nearby products, sellers and deals first.'),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.my_location, color: Colors.green),
            title: const Text('Use Current Location'),
            subtitle: const Text('Auto-detect your area'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Malawi cities', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ...cities.map(
            (city) => RadioListTile<String>(
              value: city,
              groupValue: selectedCity,
              onChanged: (value) => setState(() => selectedCity = value ?? 'Lilongwe'),
              title: Text(city),
              subtitle: Text('$city, Malawi'),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.check),
            label: Text('Use $selectedCity'),
          ),
        ],
      ),
    );
  }
}
