
import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';
import 'package:nexed/shared/widgets/custom_button.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.code,
    required this.credit,
    required this.section,
    required this.name,
    required this.doctor,
    required this.location,
    required this.progress,
    this.isHighlighted = false,
    this.onTap,
  });

  final String code;
  final String credit;
  final String section;
  final String name;
  final String doctor;
  final String location;
  final double progress;
  final bool isHighlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Course Code & Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: CustomText(
                  text: '$code // $credit',
                  fontSize: 13,
                  color: AppColor.textSecondaryColor,
                ),
              ),
              const SizedBox(width: 8),
              CustomText(
                text: section,
                fontSize: 13,
                color: AppColor.textSecondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Course Name
          CustomText(
            text: name,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),

          const SizedBox(height: 8),

          // Doctor & Location
          CustomText(
            text: '$doctor · $location',
            fontSize: 14,
            color: AppColor.textSecondaryColor,
          ),

          const SizedBox(height: 14),

          // Progress Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: 'PROGRESS',
                fontSize: 13,
                color: AppColor.textSecondaryColor,
              ),
              CustomText(
                text: '${(progress * 100).toInt()}%',
                fontSize: 13,
                color: AppColor.textSecondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),

          const SizedBox(height: 9),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: AppColor.borderColor,
              valueColor: const AlwaysStoppedAnimation(
                AppColor.appPrimaryColor,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Details Button
          CustomButton(
            text: '[ VIEW COURSE DETAILS → ]',
            height: 42,
            fontSize: 14,
            outlined: !isHighlighted,
            outlinedTextColor: AppColor.textPrimaryColor,
            outlinedBorderColor: AppColor.borderColor,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
