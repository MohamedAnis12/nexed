import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/utils/validators.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';
import 'package:nexed/features/auth/widgets/custom_text_form_field.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.isAdminMode = false});

  final bool isAdminMode;
  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _service = SignUpService();

  DateTime? _birthDate;
  String? _gender;
  UserRole _role = UserRole.student;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nationalIdController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final message = await _service.signUp(
        SignUpRequest(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          nationalId: _nationalIdController.text,
          phoneNumber: AppValidators.normalizePhone(_phoneController.text),
          // Self sign-up can only create students. Other roles are set by
          // an admin from the admin "Add user" screen.
          role: widget.isAdminMode ? _role : UserRole.student,
          birthDay: _birthDate?.day,
          birthMonth: _birthDate?.month,
          birthYear: _birthDate?.year,
          address: _addressController.text,
          gender: _gender,
        ),
      );
      if (!mounted) return;
      if (widget.isAdminMode) {
        _resetForm();
        _showSuccess(message);
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColor.successColor,
            content: Text('$message You can sign in now.'),
          ),
        );
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _nationalIdController.clear();
    _phoneController.clear();
    _addressController.clear();
    _formKey.currentState?.reset();
    setState(() {
      _birthDate = null;
      _gender = null;
      _role = UserRole.student;
    });
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColor.successColor,
          content: Text(message),
        ),
      );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColor.errorColor,
          content: Text(message),
        ),
      );
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color c, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: width),
        );
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: border(AppColor.borderColor),
      focusedBorder: border(AppColor.appPrimaryColor, width: 1.5),
      errorBorder: border(AppColor.errorColor),
      focusedErrorBorder: border(AppColor.errorColor, width: 1.5),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: CustomText(
      text: required ? '$text *' : text,
      fontSize: 14,
      color: AppColor.textSecondaryColor,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final birth = _birthDate;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.backgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: CustomText(
            text: widget.isAdminMode ? 'Add user' : 'Create account',
            fontSize: 20,
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('FULL NAME', required: true),
                      CustomTextFormField(
                        controller: _nameController,
                        hintText: 'Alex Doe',
                        validator: AppValidators.name,
                        textInputAction: TextInputAction.next,
                      ),
                      const Gap(16),
                      _label('EMAIL', required: true),
                      CustomTextFormField(
                        controller: _emailController,
                        hintText: 'alex@example.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      const Gap(16),
                      _label('PASSWORD (MIN 8 CHARACTERS)', required: true),
                      CustomTextFormField(
                        controller: _passwordController,
                        hintText: '••••••••',
                        isPassword: true,
                        validator: AppValidators.strongPassword,
                        textInputAction: TextInputAction.next,
                      ),
                      const Gap(16),
                      _label('NATIONAL ID', required: true),
                      CustomTextFormField(
                        controller: _nationalIdController,
                        hintText: '14 digits',
                        validator: AppValidators.nationalId,
                        keyboardType: TextInputType.number,
                        maxLength: 14,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                      ),
                      const Gap(16),
                      _label('PHONE NUMBER', required: true),
                      CustomTextFormField(
                        controller: _phoneController,
                        hintText: '01234567890',
                        validator: AppValidators.phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                      ),
                      const Gap(16),
                      if (widget.isAdminMode) ...[
                        _label('ROLE', required: true),
                        DropdownButtonFormField<UserRole>(
                          initialValue: _role,
                          decoration: _decoration('Select role'),
                          items: [
                            for (final r in UserRole.values)
                              DropdownMenuItem(value: r, child: Text(r.label)),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _role = v);
                          },
                        ),
                        const Gap(16),
                      ],
                      _label('DATE OF BIRTH'),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _pickBirthDate,
                        child: InputDecorator(
                          decoration: _decoration('Select date').copyWith(
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 20,
                              color: AppColor.textSecondaryColor,
                            ),
                          ),
                          child: Text(
                            birth == null
                                ? 'Select date'
                                : '${birth.day}/${birth.month}/${birth.year}',
                            style: TextStyle(
                              fontSize: 16,
                              color: birth == null
                                  ? AppColor.textMutedColor
                                  : AppColor.textPrimaryColor,
                            ),
                          ),
                        ),
                      ),
                      const Gap(16),
                      _label('GENDER'),
                      DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: _decoration('Select gender'),
                        items: const [
                          DropdownMenuItem(value: 'male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'female',
                            child: Text('Female'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _gender = v),
                      ),
                      const Gap(16),
                      _label('ADDRESS'),
                      CustomTextFormField(
                        controller: _addressController,
                        hintText: 'Cairo',
                        validator: (_) => null,
                        textInputAction: TextInputAction.done,
                      ),
                      const Gap(28),
                      CustomButton(
                        text: 'CREATE ACCOUNT',
                        isLoading: _isLoading,
                        onTap: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
