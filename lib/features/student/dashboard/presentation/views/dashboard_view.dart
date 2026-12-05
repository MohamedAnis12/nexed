import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dash_board_button.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashboard_cards.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashbord.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dead_line_card.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // SafeArea clears the notch / status bar on every device, and the
      // scroll view lets the content fit short screens and large fonts.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: "Mohamed Anis",
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Image.asset("assets/images/notification.png", width: 24),
                ],
              ),
              Divider(thickness: 2, color: AppColor.borderColor),
              Gap(20),
              CustomDashBoard(),
              Gap(5),
              CustomDashboardCards(),
              Gap(5),
              CustomText(
                text: "QUICK ACTIONS",
                color: AppColor.textSecondaryColor,
              ),
              Gap(5),
              Row(
                children: [
                  CustomDashBoardButton(
                    color: AppColor.appPrimaryColor,
                    text: 'View Courses',
                  ),
                  CustomDashBoardButton(color: null, text: 'View Tasks'),
                ],
              ),
              Gap(5),
              Row(
                children: [
                  CustomDashBoardButton(
                    color: AppColor.aiAccentColor,
                    text: '✦ AI Copilot',
                  ),
                  CustomDashBoardButton(color: null, text: 'Timetable'),
                ],
              ),
              Gap(10),
              CustomDeadLineCard(),
            ],
          ),
        ),
      ),
    );
  }
}
