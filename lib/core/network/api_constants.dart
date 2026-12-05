class ApiConstants {
  static const String baseUrl = 'https://nexed-backend-six.vercel.app';
  static const String login = '/user/login';
  static const String refresh = '/user/refresh';
  static const String logout = '/user/logout';
  static const String register = '/user/signup';
  static const String me = '/user/me';
  static const String bulkTemplate = '/init/bulkusersdownload';
  static const String bulkUpload = '/init/bulkusersupload';

  /// Requests that use the refresh cookie rather than the access token.
  static const Set<String> authPaths = {login, refresh, logout};
}
