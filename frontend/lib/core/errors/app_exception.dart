class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

String mapSupabaseError(Object error) {
  final text = error.toString();
  if (text.contains('Invalid login credentials')) {
    return 'Invalid email or password.';
  }
  if (text.contains('User already registered')) {
    return 'An account with this email already exists.';
  }
  if (text.contains('row-level security')) {
    return 'You do not have permission for this action.';
  }
  if (text.contains('profiles') &&
      (text.contains('does not exist') || text.contains('PGRST205'))) {
    return 'Database not set up. Run backend/supabase/COMPLETE_SCHEMA.sql in Supabase SQL Editor.';
  }
  if (text.contains('Could not find the table')) {
    return 'Missing database tables. Run COMPLETE_SCHEMA.sql in Supabase SQL Editor.';
  }
  if (text.contains('network') || text.contains('SocketException')) {
    return 'Network error. Check your connection.';
  }
  return text.replaceFirst('Exception: ', '').replaceFirst('AuthException: ', '');
}
