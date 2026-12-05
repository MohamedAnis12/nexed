import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomStatisticsDashboard extends StatelessWidget {
  const CustomStatisticsDashboard({
    super.key,
    required this.mainColor,
    required this.text,
    required this.value,
  });
  final Color? mainColor;
  final String text;

  /// The figure shown large on the card, e.g. '05' or '92%'.
  final String value;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Container(
          // Grows when labels wrap on narrow screens instead of overflowing.
          constraints: const BoxConstraints(minHeight: 100),
          decoration: BoxDecoration(
            color: mainColor == null ? Colors.white : Color(0xffFFFBE8),
            borderRadius: BorderRadius.circular(16),
            border: BoxBorder.all(color: mainColor ?? AppColor.borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                CustomText(
                  text: text,
                  fontSize: 16,
                  color: AppColor.textSecondaryColor,
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: mainColor == null
                        ? Colors.black
                        : AppColor.warningColor,
                  ),
                ),
                LinearProgressIndicator(
                  value: 0.7, // 70% progress
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    mainColor == null
                        ? AppColor.appPrimaryColor
                        : AppColor.warningColor,
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
