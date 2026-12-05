import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/features/student/profile/widgets/course_grade_card.dart';
import 'package:nexed/features/student/profile/widgets/overall_gpa_card.dart';
import 'package:nexed/shared/widgets/custom_button.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Future<void> _confirmLogOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppColor.errorColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await AppNavigator.logOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
               Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: "ACADEMIC PERFORMANCE",
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(8),
                  CustomText(text: "Fall 2024",color: AppColor.appPrimaryColor,),
                ],
              ),
              const Divider(thickness: 2, color: AppColor.borderColor),
              const Gap(20),
              const OverallGpaCard(),

              const SizedBox(height: 24),

              const CourseGradeCard(
                courseName: 'CS-301: Data Structures',
                grade: 'GRADE: A (94%)',
                details: ['PS1–PS3: 96%', 'MIDTERM: 92%', 'LABS: 100%'],
              ),

              const SizedBox(height: 24),

              const CourseGradeCard(
                courseName: 'SE-204: Software Architecture',
                grade: 'GRADE: A- (91%)',
                details: ['PHASE 1: 90%', 'QUIZZES: 94%', 'CODE: 89%'],
              ),

              const SizedBox(height: 24),

              const CourseGradeCard(
                courseName: 'MAT-210: Discrete Math',
                grade: 'GRADE: B+ (85%)',
                details: ['HW 1–6: 95%', 'TEST 1: 80%', 'TEST 2: 86%'],
              ),

              const SizedBox(height: 20),
              CustomButton(
                text: 'LOG OUT',
                outlined: true,
                outlinedTextColor: AppColor.errorColor,
                outlinedBorderColor: AppColor.errorColor,
                onTap: () => _confirmLogOut(context),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
