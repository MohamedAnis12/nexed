import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';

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
            border: BoxBorder.all(color: color ?? Constants.borderColor),
          ),
          child: Center(
            child: PText(
              title: text,
              customFontSize: 18,
              fontColor: color == null
                  ? Constants.textPrimaryColor
                  : (color == Constants.aiAccentColor
                        ? Constants.textPrimaryColor
                        : Colors.white),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
