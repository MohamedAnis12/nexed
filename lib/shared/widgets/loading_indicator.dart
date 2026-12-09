import 'package:material_ui/material_ui.dart';

import 'package:nexed/core/constants/constants.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: Constants.brand600),
    );
  }
}
