import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dash_board_button.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashboard_cards.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashbord.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class DashboardView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(50),
            Row(
              children: [
                CustomText(text: "Mohamed Anis", fontSize: 24),
                Spacer(),
                Icon(
                  Icons.notifications_none_outlined,
                  color: AppColor.warningColor,
                  size: 32,
                ),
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
    );
  }
}

class CustomDeadLineCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "NEXT DEADLINE",
                  color: AppColor.textSecondaryColor,
                ),
                CustomText(text: "IN 2 DAYS", color: AppColor.errorColor),
              ],
            ),
            Gap(5),
            CustomText(
              text: "CS-301: Problem Set 4 (AVL Trees)",
              fontWeight: FontWeight.bold,
            ),
            Gap(5),
            LinearProgressIndicator(
              value: 0.7, // 70% progress
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColor.appPrimaryColor,
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }
}
