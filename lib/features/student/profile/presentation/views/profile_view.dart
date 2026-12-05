import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class ProfileView extends StatelessWidget {
  const new({super.key});

  Future<void> _confirmLogOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppColor.errorColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await AppNavigator.logOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: 'Profile',
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              const Spacer(),
              CustomButton(
                text: 'LOG OUT',
                outlined: true,
                onTap: () => _confirmLogOut(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
