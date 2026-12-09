import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class OverallGpaCard extends StatelessWidget {
  const OverallGpaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // At least 190 tall, but grows with large system fonts.
      constraints: const BoxConstraints(minHeight: 190),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constants.appPrimaryColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: PText(
                  title: "OVERALL GPA",
                  customFontSize: 18,
                  fontColor: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(width: 8),
              PText(
                title: "HONOR ROLL",
                customFontSize: 18,
                fontColor: Constants.aiAccentColor,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Shrinks the big number on narrow screens rather than overflow.
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: PText(
              title: '3.84 / 4.00',
              customFontSize: 42,
              fontColor: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          const Align(
            alignment: Alignment.centerRight,
            child: PText(
              title: '18 CREDITS',
              customFontSize: 16,
              fontColor: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
