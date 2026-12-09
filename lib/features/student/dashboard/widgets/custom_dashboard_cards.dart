import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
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
                value: '05',
              ),
              CustomStatisticsDashboard(
                mainColor: null,
                text: 'UPCOMING TASKS',
                value: '03',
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
                value: '02',
              ),
              CustomStatisticsDashboard(
                mainColor: Constants.warningColor,
                text: 'AI ADVISOR SYNC',
                value: '•OPTIMAL',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
