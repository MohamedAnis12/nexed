import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dash_board_button.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashboard_cards.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashbord.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dead_line_card.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              Row(
                children: [
                  // Expanded lets a long name wrap instead of overflowing.
                  Expanded(
                    child: PText(
                      title: "Mohamed Anis",
                      customFontSize: 18,
                      fontColor: Constants.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Image.asset("assets/images/notification.png", width: 24),
                ],
              ),
              Divider(thickness: 2, color: Constants.borderColor),
              Gap(20),
              CustomDashBoard(),
              Gap(5),
              CustomDashboardCards(),
              Gap(5),
              PText(
                title: "QUICK ACTIONS",
                customFontSize: 18,
                fontColor: Constants.textSecondaryColor,
                fontWeight: FontWeight.w400,
              ),
              Gap(5),
              Row(
                children: [
                  CustomDashBoardButton(
                    color: Constants.appPrimaryColor,
                    text: 'View Courses',
                  ),
                  CustomDashBoardButton(color: null, text: 'View Tasks'),
                ],
              ),
              Gap(5),
              Row(
                children: [
                  CustomDashBoardButton(
                    color: Constants.aiAccentColor,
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
