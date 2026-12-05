import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/admin/presentation/views/admin_home_view.dart';
import 'package:nexed/features/auth/data/auth_service.dart';
import 'package:nexed/features/auth/presentation/views/login_view.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';
import 'package:nexed/features/staff/presentation/views/staff_home_view.dart';
import 'package:nexed/features/student/widgets/student_bottom_navbar.dart';

/// App-wide navigation helpers that also work outside a widget's context
/// (for example when the API reports that the session has expired).
class AppNavigator {
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// The home screen for a signed-in user's [role]: an API role name such
  /// as "staff". Null for a role the app doesn't know.
  static Widget? homeFor(String? role) => switch (UserRole.tryParse(role)) {
    UserRole.admin => const AdminHomeView(),
    UserRole.staff => const StaffHomeView(role: UserRole.staff),
    UserRole.employee => const StaffHomeView(role: UserRole.employee),
    UserRole.student => const StudentBottomNavbar(),
    null => null,
  };

  /// Clears the whole stack and shows the login screen, with an optional
  /// [message] in a snack bar.
  static void toLogin({String? message}) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (_) => false,
    );
    if (message != null) {
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColor.errorColor,
            content: Text(message),
          ),
        );
    }
  }

  static Future<void> logOut() async {
    await AuthService().logout();
    toLogin();
  }
}
