import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class CourseGradeCard extends StatelessWidget {
  const CourseGradeCard({
    super.key,
    required this.courseName,
    required this.grade,
    required this.details,
  });

  final String courseName;
  final String grade;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PText(
            title: courseName,
            customFontSize: 20,
            fontColor: Constants.textPrimaryColor,
            fontWeight: FontWeight.bold,
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xffEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: PText(
              title: grade,
              customFontSize: 16,
              fontColor: Constants.appPrimaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          // Wraps onto more lines on narrow screens instead of overflowing.
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final detail in details)
                PText(
                  title: detail,
                  customFontSize: 15,
                  fontColor: Constants.textSecondaryColor,
                  fontWeight: FontWeight.w400,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
