import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app.dart';
import 'src/core/storage/hive_boxes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for offline storage
  await HiveBoxes.initialize();

  // Initialize Firebase (web config)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyA8gE9RSC_dm5BT-lkpu_IJS0N8x4U_S6w',
      appId: '1:678368070537:web:f343658e9da8a5489eaf58',
      messagingSenderId: '678368070537',
      projectId: 'marketplace-weafrica',
      authDomain: 'marketplace-weafrica.firebaseapp.com',
      storageBucket: 'marketplace-weafrica.firebasestorage.app',
      measurementId: 'G-E0NCSK2NQW',
    ),
  );

  runApp(
    const ProviderScope(
      child: WeAfricaApp(),
    ),
  );
}