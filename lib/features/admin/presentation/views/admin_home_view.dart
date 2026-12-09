import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/features/admin/upload_students/presentation/views/upload_students_view.dart';
import 'package:nexed/features/auth/presentation/views/sign_up_view.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:nexed/shared/widgets/custom_app_bar.dart';

class AdminHomeView extends StatelessWidget {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Admin',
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _ActionCard(
                icon: Icons.person_add_alt_1_outlined,
                title: 'Add user',
                subtitle:
                    'Create one student, staff, employee or admin account',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SignUpView(isAdminMode: true),
                  ),
                ),
              ),
              const Gap(12),
              _ActionCard(
                icon: Icons.upload_file,
                title: 'Bulk upload (Excel)',
                subtitle: 'Register many users at once from an Excel template',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UploadStudentsView()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Constants.borderColor),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xffEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Constants.appPrimaryColor),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText(
                      title: title,
                      customFontSize: 17,
                      fontColor: Constants.textPrimaryColor,
                      fontWeight: FontWeight.w400,
                    ),
                    const Gap(2),
                    PText(
                      title: subtitle,
                      customFontSize: 13,
                      fontColor: Constants.textSecondaryColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Constants.textSecondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
