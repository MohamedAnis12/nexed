import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/features/student/widgets/custom_page_icon.dart';

class CustomNavBar extends StatelessWidget {
  const CustomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _labels = ['Dash', 'Courses', 'Tasks', 'Advisor', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Constants.borderColor)),
      ),
      // Keeps the tabs above the iPhone home indicator / Android gesture bar.
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              for (var i = 0; i < _labels.length; i++)
                // Each tab gets an equal share of the width, so the bar fits
                // any screen instead of needing a fixed 385px.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: CustomPageIcon(
                      index: i,
                      currentIndex: currentIndex,
                      text: _labels[i],
                      onTap: () => onTap(i),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
