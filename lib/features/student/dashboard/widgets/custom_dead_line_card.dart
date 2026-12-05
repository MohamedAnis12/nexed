import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomDeadLineCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderColor),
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
                  child: CustomText(
                    text: "NEXT DEADLINE",
                    color: AppColor.textSecondaryColor,
                  ),
                ),
                CustomText(text: "IN 2 DAYS", color: AppColor.errorColor),
              ],
            ),
            Gap(5),
            CustomText(
              text: "CS-301: Problem Set 4 (AVL Trees)",
              fontWeight: FontWeight.bold,
            ),
            Gap(5),
            LinearProgressIndicator(
              value: 0.7, // 70% progress
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColor.appPrimaryColor,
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
