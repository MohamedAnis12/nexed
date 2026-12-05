import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/student/dashboard/widgets/custom_statistics_dashbord.dart';

class CustomDashboardCards extends StatelessWidget {
  const CustomDashboardCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // IntrinsicHeight + stretch keeps both cards in a row the same height.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomStatisticsDashboard(
                mainColor: null,
                text: 'COURSES',
                static: '05',
              ),
              CustomStatisticsDashboard(
                mainColor: null,
                text: 'UPCOMING TASKS',
                static: '03',
              ),
            ],
          ),
        ),
        Gap(5),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomStatisticsDashboard(
                mainColor: null,
                text: 'NOTIFICATIONS',
                static: '02',
              ),
              CustomStatisticsDashboard(
                mainColor: AppColor.warningColor,
                text: 'AI ADVISOR SYNC',
                static: '•OPTIMAL',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
