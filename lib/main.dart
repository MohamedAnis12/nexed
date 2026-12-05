import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/features/auth/presentation/views/login_view.dart';

void main() {
  DioClient.onSessionExpired = () =>
      AppNavigator.toLogin(message: ApiException.sessionExpiredMessage);
  runApp(const NexED());
}

class NexED extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.navigatorKey,
      scaffoldMessengerKey: AppNavigator.messengerKey,
      title: 'NexED',
      theme: ThemeData(
        // Brand colours for every Material widget (date picker, dropdowns,
        // checkboxes, progress, dialogs) instead of Flutter's default purple.
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColor.appPrimaryColor,
          primary: AppColor.appPrimaryColor,
          secondary: AppColor.appSecondaryColor,
          error: AppColor.errorColor,
          surface: Colors.white,
          onSurface: AppColor.textPrimaryColor,
        ),
        scaffoldBackgroundColor: AppColor.backgroundColor,
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColor.appPrimaryColor,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColor.appPrimaryColor,
          selectionHandleColor: AppColor.appPrimaryColor,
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
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColor.appPrimaryColor),
            ),
          );
        }
        final role = snapshot.data;
        return role == null ? const LoginView() : AppNavigator.homeFor(role);
      },
    );
  }
}
