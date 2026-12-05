import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/features/auth/data/auth_service.dart';
import 'package:nexed/features/auth/widgets/custom_text_form_field.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomLoginForm extends StatefulWidget {
  const CustomLoginForm({super.key});

  @override
  State<CustomLoginForm> createState() => _CustomLoginFormState();
}

class _CustomLoginFormState extends State<CustomLoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final result = await _authService.login(
        email: _emailController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;

      // AuthService only signs in users whose role the app knows.
      final home = AppNavigator.homeFor(result.user.role)!;

      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => home));
    } on ApiException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColor.errorColor,
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  void _showForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot your password?'),
        content: const Text(
          'Passwords are managed by your university. Ask the admin office '
          'to reset yours, then sign in with the new password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: 'UNIVERSITY EMAIL',
            fontSize: 14,
            color: AppColor.textSecondaryColor,
          ),
          const Gap(8),
          CustomTextFormField(
            controller: _emailController,
            hintText: 'name@university.edu',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const Gap(20),
          CustomText(
            text: 'PASSWORD',
            fontSize: 14,
            color: AppColor.textSecondaryColor,
          ),
          const Gap(8),
          CustomTextFormField(
            controller: _passwordController,
            hintText: '••••••••',
            isPassword: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const Gap(8),
          Row(
            children: [
              Checkbox(
                activeColor: AppColor.appPrimaryColor,
                value: _rememberMe,
                onChanged: (v) => setState(() => _rememberMe = v ?? false),
              ),
              GestureDetector(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: CustomText(
                  text: 'Remember me',
                  fontSize: 14,
                  color: AppColor.textSecondaryColor,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _showForgotPassword,
                child: CustomText(
                  text: 'Forgot?',
                  fontSize: 14,
                  color: AppColor.appPrimaryColor,
                ),
              ),
            ],
          ),
          const Gap(20),
          CustomButton(
            text: 'SIGN IN →',
            isLoading: _isLoading,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
