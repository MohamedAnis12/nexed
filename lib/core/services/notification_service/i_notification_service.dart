/// Receives Firebase Cloud Messaging push notifications while the app is in
/// the foreground or background (not when it is terminated).
abstract class INotificationService {
  /// Requests permission, creates the Android channel and starts listening
  /// for foreground messages. Safe to call twice.
  Future<void> initialize();

  /// The device's FCM token, to register with the backend.
  Future<String?> getToken();

  /// Emits a new token whenever FCM rotates it.
  Stream<String> get onTokenRefresh;

  /// Stops listening (e.g. on logout) and deletes the device token.
  Future<void> dispose();
}
