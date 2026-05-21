import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../../core/network/supabase_database_datasource.dart';
import '../../../../../../core/storage/supabase_storage_datasource.dart';

class IdVerificationScreen extends StatefulWidget {
  const IdVerificationScreen({super.key});

  @override
  State<IdVerificationScreen> createState() => _IdVerificationScreenState();
}

class _IdVerificationScreenState extends State<IdVerificationScreen> {
  final ImagePicker _picker = ImagePicker();

  String? _selectedType;
  XFile? _documentPhoto;
  Uint8List? _documentPhotoBytes;

  void _selectType(String type) {
    setState(() => _selectedType = type);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    setState(() {
      _documentPhoto = image;
      _documentPhotoBytes = bytes;
    });
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take photo'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startVerification() async {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose National ID or Passport first')),
      );
      return;
    }

    if (_documentPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Take or upload your document photo first')),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in')),
        );
        return;
      }

      final dio = Dio();
      final storage = SupabaseStorageDataSource(dio: dio, bucket: 'verification-documents');
      final database = SupabaseDatabaseDataSource(dio: dio);

      final imageUrl = await storage.uploadImage(_documentPhoto!, productId: user.uid);

      await database.insert('identity_verifications', {
        'user_id': user.uid,
        'verification_type': 'identity',
        'government_id_type': _selectedType,
        'document_url': imageUrl,
        'verification_status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      Navigator.pop(context);

      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Verification submitted'),
          content: Text('Your $_selectedType document was submitted for review.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _selectedType != null && _documentPhoto != null;

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('ID Verification')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.badge, size: 72, color: Colors.green),
          const SizedBox(height: 16),
          const Text(
            'Verify your identity',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Choose document type, then take or upload a clear photo.'),
          const SizedBox(height: 24),

          _tile(
            Icons.credit_card,
            'National ID',
            'Use your national identity card',
            selected: _selectedType == 'National ID',
            onTap: () => _selectType('National ID'),
          ),
          _tile(
            Icons.flight,
            'Passport',
            'Use your passport document',
            selected: _selectedType == 'Passport',
            onTap: () => _selectType('Passport'),
          ),
          _tile(
            Icons.camera_alt,
            'Take or upload photo',
            _documentPhoto == null ? 'Required' : 'Photo added',
            selected: _documentPhoto != null,
            onTap: _showPhotoOptions,
          ),

          if (_documentPhoto != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: kIsWeb && _documentPhotoBytes != null
                  ? Image.memory(
                      _documentPhotoBytes!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(_documentPhoto!.path),
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),
          ],

          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: canSubmit ? _startVerification : null,
            icon: const Icon(Icons.upload_file),
            label: Text(canSubmit ? 'Submit Verification' : 'Complete Required Steps'),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: selected ? Colors.green : null),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.chevron_right,
          color: selected ? Colors.green : null,
        ),
      ),
    );
  }
}
