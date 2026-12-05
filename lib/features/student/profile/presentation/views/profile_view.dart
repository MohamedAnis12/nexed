import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/features/student/Profile/widgets/course_grade_card.dart';
import 'package:nexed/features/student/Profile/widgets/overall_gpa_card.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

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
                  CustomText(
                    text: "ACADEMIC PERFORMANCE",
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  Spacer(),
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
            ],
          ),
        ),
      ),
    );
  }
}
