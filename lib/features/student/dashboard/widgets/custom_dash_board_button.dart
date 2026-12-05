import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomDashBoardButton extends StatelessWidget {
  const CustomDashBoardButton({
    super.key,
    required this.color,
    required this.text,
  });
  final Color? color;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: color ?? Colors.white,
            border: BoxBorder.all(color: color ?? AppColor.borderColor),
          ),
          child: Center(
            child: CustomText(
              text: text,
              color: color == null
                  ? AppColor.textPrimaryColor
                  : (color == AppColor.aiAccentColor
                        ? AppColor.textPrimaryColor
                        : Colors.white),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
