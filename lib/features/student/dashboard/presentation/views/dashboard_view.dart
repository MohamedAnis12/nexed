import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_dashbord.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_gpa_dashbord.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_statistics_dashbord.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class DashboardView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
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
            Row(
              children: [
                CustomStatisticsDashboard(
                  mainColor: AppColor.backgroundColor,
                  text: 'ATTENDANCE',
                  static: '92%',
                ),
                CustomStatisticsDashboard(
                  mainColor: AppColor.backgroundColor,
                  text: 'ATTENDANCE',
                  static: '92%',
                ),
              ],
            ),
            Gap(5),
             Row(
              children: [
                CustomStatisticsDashboard(
                  mainColor: AppColor.backgroundColor,
                  text: 'ATTENDANCE',
                  static: '92%',
                ),
                CustomStatisticsDashboard(
                  mainColor: AppColor.backgroundColor,
                  text: 'ATTENDANCE',
                  static: '92%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
