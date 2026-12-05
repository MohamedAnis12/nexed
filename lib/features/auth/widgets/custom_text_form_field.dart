import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/utils/validators.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.validator,
    this.inputFormatters,
    this.maxLength,
  });

  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool isVisible = false; // true = password shown
  @override
  Widget build(BuildContext context) {
    return TextSelectionTheme(
      data: const TextSelectionThemeData(
        cursorColor: AppColor.appPrimaryColor,
        selectionColor: Color.fromARGB(75, 29, 79, 216),
        selectionHandleColor: AppColor.appPrimaryColor,
      ),
      child: TextFormField(
        validator:
            widget.validator ??
            (widget.isPassword
                ? (value) => AppValidators.password(value)
                : (value) => AppValidators.email(value)),
        inputFormatters: widget.inputFormatters,
        maxLength: widget.maxLength,
        controller: widget.controller,
        obscureText: widget.isPassword && !isVisible,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          hintText: widget.hintText,
          counterText: '',
          labelStyle: TextStyle(color: AppColor.textSecondaryColor),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColor.appPrimaryColor,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.errorColor),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColor.errorColor,
              width: 1.5,
            ),
          ),

          suffixIcon: widget.isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      isVisible = !isVisible;
                    });
                  },
                  icon: Icon(
                    isVisible ? Icons.visibility_off : Icons.visibility,
                    color: AppColor.textSecondaryColor,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
