import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';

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
            color: Constants.appPrimaryColor,
            borderRadius: BorderRadius.circular(16),
            border: BoxBorder.all(color: Constants.borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText(
                  title: "CUMULATIVE GPA",
                  customFontSize: 16,
                  fontColor: Colors.white,
                  fontWeight: FontWeight.w400,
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
