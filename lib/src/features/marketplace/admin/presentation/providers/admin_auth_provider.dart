import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple admin authentication state for the web-only admin panel
final adminAuthenticatedProvider = StateProvider<bool>((ref) => false);