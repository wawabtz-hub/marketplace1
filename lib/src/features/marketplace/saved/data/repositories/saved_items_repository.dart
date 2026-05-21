import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../core/network/supabase_database_datasource.dart';

class SavedItemsRepository {
  final SupabaseDatabaseDataSource _db =
      SupabaseDatabaseDataSource(dio: Dio());

  Future<List<Map<String, dynamic>>> fetchSavedItems() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    return _db.fetch(
      'saved_items',
      filters: {'user_id': 'eq.${user.uid}'},
      orderBy: 'created_at.desc',
      limit: 100,
    );
  }
}
