
import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';

class CourseProgressBar extends StatelessWidget {
  const CourseProgressBar({
    super.key,
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 5,
        backgroundColor: AppColor.borderColor,
        valueColor: const AlwaysStoppedAnimation(
          AppColor.appPrimaryColor,
        ),
      ),
    );
  }
}
