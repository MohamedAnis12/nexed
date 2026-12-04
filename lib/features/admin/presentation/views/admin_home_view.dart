import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/admin/upload_students/presentation/views/upload_students_view.dart';
import 'package:nexed/features/auth/data/auth_service.dart';
import 'package:nexed/features/auth/presentation/views/login_view.dart';
import 'package:nexed/features/auth/presentation/views/sign_up_view.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class AdminHomeView extends StatelessWidget {
  const AdminHomeView({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: CustomText(text: 'Admin', fontSize: 22),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, color: AppColor.textSecondaryColor),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _ActionCard(
                icon: Icons.person_add_alt_1_outlined,
                title: 'Add user',
                subtitle: 'Create a single student, doctor or admin account',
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
                subtitle: 'Register many students from one Excel sheet',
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
            border: Border.all(color: AppColor.borderColor),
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
                child: Icon(icon, color: AppColor.appPrimaryColor),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(text: title, fontSize: 17),
                    const Gap(2),
                    CustomText(
                      text: subtitle,
                      fontSize: 13,
                      color: AppColor.textSecondaryColor,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColor.textSecondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
