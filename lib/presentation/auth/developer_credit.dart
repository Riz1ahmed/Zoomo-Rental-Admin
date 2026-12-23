import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common/rental_design.dart';

typedef ExternalWebsiteLauncher = Future<bool> Function(
  Uri uri, {
  LaunchMode mode,
});

/// Discreet attribution and an explicit, accessible external website link.
class DeveloperCredit extends StatelessWidget {
  final ExternalWebsiteLauncher launcher;
  const DeveloperCredit({super.key, this.launcher = launchUrl});

  Future<void> _openWebsite(BuildContext context) async {
    bool opened = false;
    try {
      opened = await launcher(
        Uri.parse('https://tricodelab.com'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // A missing browser must not prevent use of the app.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the website. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Semantics(
      link: true,
      label: 'Tricode Lab website',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openWebsite(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Developed by',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 11, color: RentalDesign.muted),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tricode Lab',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: RentalDesign.green,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 16, color: RentalDesign.green),
            ],
          ),
        ),
      ),
    ),
  );
}
