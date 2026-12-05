import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/app_color.dart';

class CustomText extends StatelessWidget {
  const CustomText({
    super.key,
    required this.text,
    this.fontSize = 18,
    this.color = AppColor.textPrimaryColor, this.fontWeight,
  });
  final String text;
  final double fontSize;
  final Color color;
  final FontWeight? fontWeight;
  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(fontSize: fontSize,color: color,fontWeight:fontWeight ));
  }
}