import 'package:flutter/material.dart';
import '../rental_design.dart';

/// Shared primary action matching the approved rental UI.
class RentalPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingLabel;

  const RentalPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) => ElevatedButton(
        style: RentalDesign.lightTheme.elevatedButtonTheme.style,
        onPressed: loading ? null : onPressed,
        child: loading
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: RentalDesign.ink),
                  ),
                  if (loadingLabel != null) ...[
                    const SizedBox(width: 10),
                    Flexible(child: Text(loadingLabel!)),
                  ],
                ],
              )
            : Text(label),
      );
}
