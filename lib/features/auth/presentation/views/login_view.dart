import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/auth/presentation/views/sign_up_view.dart';
import 'package:nexed/features/auth/widgets/custom_login_form.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset('assets/images/Logo.png', width: 220),
                    ),
                    const Gap(8),
                    Center(
                      child: CustomText(
                        text: 'AI-Powered University Management',
                        fontSize: 15,
                        color: AppColor.appPrimaryColor,
                      ),
                    ),
                    const Gap(48),
                    CustomText(
                      text: 'Welcome back',
                      fontSize: 26,
                    ),
                    const Gap(4),
                    CustomText(
                      text: 'Sign in to continue',
                      fontSize: 15,
                      color: AppColor.textSecondaryColor,
                    ),
                    const Gap(28),
                    const CustomLoginForm(),
                    const Gap(16),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SignUpView(),
                          ),
                        ),
                        child: Text(
                          "Don't have an account? Sign up",
                          style: TextStyle(color: AppColor.appPrimaryColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
