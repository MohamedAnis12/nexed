import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_gpa_dashbord.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_statistics_dashbord.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class CustomDashBoard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: BoxBorder.all(color: Constants.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PText(
              title: "FALL 2024 · CS YEAR 2",
              customFontSize: 16,
              fontColor: Constants.textSecondaryColor,
              fontWeight: FontWeight.w400,
            ),
            Container(
              decoration: BoxDecoration(
                color: Color(0xffEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: PText(
                  title: "welcome back, Anis 👋",
                  customFontSize: 18,
                  fontColor: Constants.appPrimaryColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Gap(5),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomGpaDashboard(),
                  CustomStatisticsDashboard(
                    mainColor: null,
                    text: 'ATTENDANCE',
                    value: '92%',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
