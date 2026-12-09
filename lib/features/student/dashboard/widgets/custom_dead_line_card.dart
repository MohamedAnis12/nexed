import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class CustomDeadLineCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Constants.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: PText(
                    title: "NEXT DEADLINE",
                    customFontSize: 18,
                    fontColor: Constants.textSecondaryColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                PText(
                  title: "IN 2 DAYS",
                  customFontSize: 18,
                  fontColor: Constants.errorColor,
                  fontWeight: FontWeight.w400,
                ),
              ],
            ),
            Gap(5),
            PText(
              title: "CS-301: Problem Set 4 (AVL Trees)",
              customFontSize: 18,
              fontColor: Constants.textPrimaryColor,
              fontWeight: FontWeight.bold,
            ),
            Gap(5),
            LinearProgressIndicator(
              value: 0.7, // 70% progress
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                Constants.appPrimaryColor,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }
}
