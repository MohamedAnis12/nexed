import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/core/navigation/app_navigator.dart';
import 'package:nexed/features/student/profile/widgets/course_grade_card.dart';
import 'package:nexed/features/student/profile/widgets/overall_gpa_card.dart';
import 'package:nexed/shared/widgets/p_button.dart';
import 'package:nexed/shared/widgets/p_text.dart';
import 'package:nexed/shared/widgets/p_alert_dialog.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Future<void> _confirmLogOut(BuildContext context) async {
    final confirmed = await PAlertDialog.showConfirmation(
      context: context,
      title: 'Log out?',
      body: 'You will need to sign in again.',
      cancelText: 'Cancel',
      confirmText: 'Log out',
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
                    child: PText(
                      title: "ACADEMIC PERFORMANCE",
                      customFontSize: 18,
                      fontColor: Constants.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(8),
                  PText(
                    title: "Fall 2024",
                    customFontSize: 18,
                    fontColor: Constants.appPrimaryColor,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
              const Divider(thickness: 2, color: Constants.borderColor),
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
              PButton(
                title: 'LOG OUT',
                onPressed: () => _confirmLogOut(context),
                style: PStyle.secondary,
                isFitWidth: true,
                textColor: Constants.errorColor,
                borderColor: Constants.errorColor,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
