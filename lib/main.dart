import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/core/services/notification_service/notification_service.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/features/auth/presentation/views/login_view.dart';
import 'package:nexed/core/widgets/loading_indicator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await NotificationService().initialize();
  DioClient.onSessionExpired = () =>
      AppNavigator.toLogin(message: ApiException.sessionExpiredMessage);
  runApp(const NexED());
}

class NexED extends StatelessWidget {
  const new({super.key});
  static final GlobalKey<NavigatorState> navigatorKey =
      AppNavigator.navigatorKey;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: AppNavigator.messengerKey,
      title: 'NexED',
      theme: ThemeData(
        // Brand colours for every Material widget (date picker, dropdowns,
        // checkboxes, progress, dialogs) instead of Flutter's default purple.
        colorScheme: ColorScheme.fromSeed(
          seedColor: Constants.appPrimaryColor,
          primary: Constants.appPrimaryColor,
          secondary: Constants.appSecondaryColor,
          error: Constants.errorColor,
          surface: Colors.white,
          onSurface: Constants.textPrimaryColor,
        ),
        scaffoldBackgroundColor: Constants.backgroundColor,
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Constants.appPrimaryColor,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Constants.appPrimaryColor,
          selectionHandleColor: Constants.appPrimaryColor,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// Opens the right home screen when a remembered login exists, otherwise
/// the login screen.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Created once, so rebuilds don't re-read storage.
  late final Future<String?> _role = _savedRole();

  static Future<String?> _savedRole() async {
    final token = await TokenStorage.read();
    if (token == null || token.isEmpty) return null;
    return TokenStorage.readRole();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _role,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: LoadingIndicator());
        }
        final role = snapshot.data;
        return AppNavigator.homeFor(role) ?? const LoginView();
      },
    );
  }
}
