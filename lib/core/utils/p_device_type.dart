import 'package:material_ui/material_ui.dart';

class PDeviceType {
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide >= 600;
}
