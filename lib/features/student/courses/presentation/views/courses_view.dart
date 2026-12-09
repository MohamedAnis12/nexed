import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/features/student/courses/widgets/course_card.dart';
import 'package:nexed/shared/widgets/p_text.dart';

class CoursesView extends StatelessWidget {
  const CoursesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            children: [
              // Credit Hours
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: PText(
                            title: "ENROLLED COURSES",
                            customFontSize: 18,
                            fontColor: Constants.textPrimaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Gap(8),
                        PText(
                          title: "5 ACTIVE",
                          customFontSize: 18,
                          fontColor: Constants.appPrimaryColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                    Divider(thickness: 2, color: Constants.borderColor),
                    Gap(20),
                    Container(
                      width: double.infinity,
                      height: 35,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xffE0E7F0),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const PText(
                        title: '18 Credit hours enrolled',
                        customFontSize: 12,
                        fontColor: Constants.textSecondaryColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 12),

                    CourseCard(
                      code: 'CS-301',
                      credit: '4.0 CR',
                      section: 'SEC 02',
                      name: 'Data Structures & Algorithms',
                      doctor: 'Dr. Robert Vance',
                      location: 'Hall 4-B',
                      progress: 0.75,
                      isHighlighted: true,
                      onTap: () {},
                    ),

                    const SizedBox(height: 12),

                    CourseCard(
                      code: 'SE-204',
                      credit: '3.0 CR',
                      section: 'SEC 02',
                      name: 'Software Architecture',
                      doctor: 'Dr. Elena Romanov',
                      location: 'Lab 302',
                      progress: 0.60,
                      onTap: () {},
                    ),

                    const SizedBox(height: 12),

                    CourseCard(
                      code: 'AI-401',
                      credit: '4.0 CR',
                      section: 'SEC 02',
                      name: 'Artificial Intelligence & ML',
                      doctor: 'Prof. Alan Mitchell',
                      location: 'Audit I',
                      progress: 0.45,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
