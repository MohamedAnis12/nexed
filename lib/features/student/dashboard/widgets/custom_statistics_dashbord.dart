import 'package:flutter/material.dart';
import 'package:nexed/core/constants/app_color.dart';
import 'package:nexed/shared/widgets/custom_text.dart';

class CustomStatisticsDashboard extends StatelessWidget {
  const CustomStatisticsDashboard({
    super.key,
    required this.mainColor,
    required this.text,
    required this.static,
  });
  final Color mainColor;
  final String text;
  final String static;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: BoxBorder.all(color: AppColor.borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: text, fontSize: 16),
                Text(
                  static,
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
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
        ),
      ),
    );
  }
}
