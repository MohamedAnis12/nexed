import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:nexed/shared/widgets/p_button.dart';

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
                child: PText(
                  title: '$code // $credit',
                  customFontSize: 13,
                  fontColor: Constants.textSecondaryColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(width: 8),
              PText(
                title: section,
                customFontSize: 13,
                fontColor: Constants.textSecondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Course Name
          PText(
            title: name,
            customFontSize: 20,
            fontColor: Constants.textPrimaryColor,
            fontWeight: FontWeight.bold,
          ),

          const SizedBox(height: 8),

          // Doctor & Location
          PText(
            title: '$doctor · $location',
            customFontSize: 14,
            fontColor: Constants.textSecondaryColor,
            fontWeight: FontWeight.w400,
          ),

          const SizedBox(height: 14),

          // Progress Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const PText(
                title: 'PROGRESS',
                customFontSize: 13,
                fontColor: Constants.textSecondaryColor,
                fontWeight: FontWeight.w400,
              ),
              PText(
                title: '${(progress * 100).toInt()}%',
                customFontSize: 13,
                fontColor: Constants.textSecondaryColor,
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
              backgroundColor: Constants.borderColor,
              valueColor: const AlwaysStoppedAnimation(
                Constants.appPrimaryColor,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Details Button
          PButton(
            title: '[ VIEW COURSE DETAILS → ]',
            onPressed: onTap,
            style: isHighlighted ? PStyle.primary : PStyle.secondary,
            isFitWidth: true,
            height: 42,
            textColor: isHighlighted ? null : Constants.textPrimaryColor,
            borderColor: isHighlighted ? null : Constants.borderColor,
          ),
        ],
      ),
    );
  }
}
