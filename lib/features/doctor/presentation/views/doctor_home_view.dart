import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

/// Home screen for doctors. The doctor features are not built yet, so this
/// only confirms the role and offers log out.
class DoctorHomeView extends StatelessWidget {
  const DoctorHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: CustomText(text: 'Doctor', fontSize: 22),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: AppNavigator.logOut,
            icon: const Icon(Icons.logout, color: AppColor.textSecondaryColor),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: CustomText(
            text: 'Doctor tools are coming soon.',
            fontSize: 16,
            color: AppColor.textSecondaryColor,
          ),
        ),
      ),
    );
  }
}
