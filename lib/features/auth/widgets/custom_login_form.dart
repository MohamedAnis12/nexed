import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/features/auth/data/auth_service.dart';
import 'package:nexed/features/auth/widgets/custom_text_form_field.dart';
import 'package:nexed/shared/widgets/p_button.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:nexed/shared/widgets/toasters_util.dart';
import 'package:nexed/shared/widgets/p_alert_dialog.dart';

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
    ToastersUtil.showFailed(msg: message, context: context);
  }

  void _showForgotPassword() {
    PAlertDialog.showAlert(
      context: context,
      title: 'Forgot your password?',
      body:
          'Passwords are managed by your university. Ask the admin office '
          'to reset yours, then sign in with the new password.',
      confirmText: 'OK',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PText(
            title: 'UNIVERSITY EMAIL',
            customFontSize: 14,
            fontColor: Constants.textSecondaryColor,
            fontWeight: FontWeight.w400,
          ),
          const Gap(8),
          CustomTextFormField(
            controller: _emailController,
            hintText: 'name@university.edu',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const Gap(20),
          PText(
            title: 'PASSWORD',
            customFontSize: 14,
            fontColor: Constants.textSecondaryColor,
            fontWeight: FontWeight.w400,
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
                activeColor: Constants.appPrimaryColor,
                value: _rememberMe,
                onChanged: (v) => setState(() => _rememberMe = v ?? false),
              ),
              GestureDetector(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: PText(
                  title: 'Remember me',
                  customFontSize: 14,
                  fontColor: Constants.textSecondaryColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _showForgotPassword,
                child: PText(
                  title: 'Forgot?',
                  customFontSize: 14,
                  fontColor: Constants.appPrimaryColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const Gap(20),
          PButton(
            title: 'SIGN IN →',
            onPressed: _submit,
            style: PStyle.primary,
            isFitWidth: true,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
