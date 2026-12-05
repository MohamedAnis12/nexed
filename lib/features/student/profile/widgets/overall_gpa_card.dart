import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class OverallGpaCard extends StatelessWidget {
  const OverallGpaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 190,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.appPrimaryColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(text: "OVERALL GPA", color: Colors.white),
              CustomText(
                text: "HONOR ROLL",
                color: AppColor.aiAccentColor,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
          const CustomText(
            text: '3.84 / 4.00',
            fontSize: 42,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),

          const Align(
            alignment: Alignment.centerRight,
            child: CustomText(
              text: '18 CREDITS',
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
    ;
  }
}
