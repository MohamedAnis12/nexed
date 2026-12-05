import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomGpaDashboard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Container(
          // Grows when labels wrap on narrow screens instead of overflowing.
          constraints: const BoxConstraints(minHeight: 100),
          decoration: BoxDecoration(
            color: AppColor.appPrimaryColor,
            borderRadius: BorderRadius.circular(16),
            border: BoxBorder.all(color: AppColor.borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "CUMULATIVE GPA",
                  color: Colors.white,
                  fontSize: 16,
                ),
                Text(
                  "3.8",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
