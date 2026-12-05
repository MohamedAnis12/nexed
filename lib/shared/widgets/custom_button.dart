import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
    this.outlined = false,
    this.height = 56,
    this.fontSize = 18,
    this.outlinedTextColor,
    this.outlinedBorderColor,
  });

  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool outlined;
  final double height;
  final double fontSize;
  final Color? outlinedTextColor;
  final Color? outlinedBorderColor;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null || isLoading;

    final foreground = outlined
        ? (outlinedTextColor ?? AppColor.appPrimaryColor)
        : Colors.white;

    return Opacity(
      opacity: onTap == null && !isLoading ? 0.5 : 1,
      child: Material(
        color: outlined ? Colors.white : AppColor.appPrimaryColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: disabled ? null : onTap,
          child: Container(
            height: height,
            width: double.infinity,
            decoration: outlined
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: outlinedBorderColor ??
                          AppColor.appPrimaryColor,
                    ),
                  )
                : null,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: foreground,
                      ),
                    )
                  : CustomText(
                      text: text,
                      fontSize: fontSize,
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
