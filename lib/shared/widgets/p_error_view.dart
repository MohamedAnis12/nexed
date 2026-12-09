import 'package:material_ui/material_ui.dart';
import 'package:nexed/core/constants/constants.dart';
import 'package:nexed/shared/widgets/p_button.dart';
import 'package:nexed/shared/widgets/p_text.dart';

/// Full-area error message with an optional retry button.
class PErrorView extends StatelessWidget {
  const PErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Constants.errorColor,
              ),
            ),
            const SizedBox(height: 16),
            PText(
              title: message,
              size: PSize.textMD,
              fontWeight: FontWeight.w400,
              fontColor: Constants.textSecondaryColor,
              alignText: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              PButton(
                title: 'Retry',
                leftIcon: Icons.refresh,
                style: PStyle.primary,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
