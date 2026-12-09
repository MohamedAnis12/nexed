import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';

class CustomPageIcon extends StatelessWidget {
  const CustomPageIcon({
    super.key,
    required this.index,
    required this.text,
    required this.currentIndex,
    required this.onTap,
  });

  final int index;
  final int currentIndex;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? Constants.appPrimaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Center(
            // Shrinks the label instead of overflowing on narrow screens or
            // with large system font sizes.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Constants.textSecondaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
