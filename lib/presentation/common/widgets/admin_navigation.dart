import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';

import '../rental_design.dart';
import '../admin_shell.dart';

enum AdminTab {
  home('Home', Icons.home_outlined),
  clients('Clients', Icons.people_outline_rounded),
  bikes('Bikes', Icons.pedal_bike_outlined),
  payments('Payments', Icons.account_balance_wallet_outlined);

  final String label;
  final IconData icon;
  const AdminTab(this.label, this.icon);
}

class AdminNavigation extends StatelessWidget {
  final AdminRepository repository;
  final AdminTab selected;
  final ValueChanged<AdminTab>? onSelected;
  const AdminNavigation({
    super.key,
    required this.repository,
    required this.selected,
    this.onSelected,
  });
  void _open(BuildContext context, AdminTab tab) {
    if (tab == selected) return;
    if (onSelected != null) {
      onSelected!(tab);
      return;
    }
    // A scoped history or standalone screen can return to the tab shell.
    // Use an instantaneous route so even this fallback never slides the bar.
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            AdminShell(firestore: repository, initialTab: tab),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: RentalDesign.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            for (final tab in AdminTab.values)
              Expanded(
                child: Semantics(
                  selected: tab == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => _open(context, tab),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      decoration: BoxDecoration(
                        color: tab == selected
                            ? RentalDesign.ink
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 7),
                          Icon(
                            tab.icon,
                            size: 23,
                            color: tab == selected
                                ? RentalDesign.lime
                                : RentalDesign.muted,
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            child: Text(
                              tab.label,
                              style: TextStyle(
                                fontSize: 11,
                                color: tab == selected
                                    ? Colors.white
                                    : RentalDesign.muted,
                                fontWeight: tab == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
