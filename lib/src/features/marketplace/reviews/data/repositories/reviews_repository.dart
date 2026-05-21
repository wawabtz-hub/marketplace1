import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../core/network/supabase_database_datasource.dart';

class ReviewsRepository {
  final SupabaseDatabaseDataSource _db =
      SupabaseDatabaseDataSource(dio: Dio());

  Future<List<Map<String, dynamic>>> fetchMyReviews() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    return _db.fetch(
      'reviews',
      filters: {
        'reviewed_user_id': 'eq.${user.uid}',
      },
      orderBy: 'created_at.desc',
      limit: 100,
    );
  }

  Future<List<Map<String, dynamic>>> fetchPendingReviews() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    return _db.fetch(
      'orders',
      filters: {
        'buyer_id': 'eq.${user.uid}',
        'status': 'eq.completed',
      },
      orderBy: 'updated_at.desc',
      limit: 100,
    );
  }

  Future<void> submitReview({
    required String reviewedUserId,
    required String orderId,
    required int rating,
    required String comment,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.insert('reviews', {
      'reviewer_user_id': user.uid,
      'reviewed_user_id': reviewedUserId,
      'order_id': orderId,
      'rating': rating,
      'comment': comment,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
