import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:nexed/shared/widgets/custom_app_bar.dart';

/// Home screen for staff and employees. Their features are not built yet,
/// so this only confirms the role and offers log out.
class StaffHomeView extends StatelessWidget {
  const StaffHomeView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: role.label,
        isBackButton: false,
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: AppNavigator.logOut,
            icon: const Icon(Icons.logout, color: Constants.textSecondaryColor),
          ),
        ],
        backgroundColor: Constants.backgroundColor,
        hasElevation: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: PText(
            title: '${role.label} tools are coming soon.',
            customFontSize: 16,
            fontColor: Constants.textSecondaryColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
