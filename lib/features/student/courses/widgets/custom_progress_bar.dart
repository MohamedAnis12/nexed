import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';

class CourseProgressBar extends StatelessWidget {
  const CourseProgressBar({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 5,
        backgroundColor: Constants.borderColor,
        valueColor: const AlwaysStoppedAnimation(Constants.appPrimaryColor),
      ),
    );
  }
}
