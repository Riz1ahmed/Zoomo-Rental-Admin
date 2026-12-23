import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';

import '../rental_design.dart';
import '../admin_shell.dart';

enum AdminTab {
  home('Home', Icons.home_outlined),
  clients('Riders', Icons.people_outline_rounded),
  bikes('Bikes', Icons.pedal_bike_outlined),
  payments('Payments', Icons.account_balance_wallet_outlined);

  final String label;
  final IconData icon;
  const AdminTab(this.label, this.icon);
}

class AdminNavigation extends StatelessWidget {
  static const _outerGap = 20.0;
  final AdminRepository repository;
  final AdminTab selected;
  final ValueChanged<AdminTab>? onSelected;
  final bool extendIntoSystemArea;
  const AdminNavigation({
    super.key,
    required this.repository,
    required this.selected,
    this.onSelected,
    this.extendIntoSystemArea = false,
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
        settings: const RouteSettings(name: AdminShell.routeName),
        pageBuilder: (_, _, _) =>
            AdminShell(firestore: repository, initialTab: tab),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = SafeArea(
      top: false,
      bottom: !extendIntoSystemArea,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_outerGap, 6, _outerGap, _outerGap),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: RentalDesign.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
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
    if (!extendIntoSystemArea) return card;
    final media = MediaQuery.of(context);
    final bottom = media.viewInsets.bottom > 0
        ? 0.0
        : math.max(media.padding.bottom, media.viewPadding.bottom);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        card,
        // Only a genuinely visible platform inset (bar or cutout) is reserved.
        // Android handles system gestures itself when the bar is hidden. In a
        // visible inset, allow underlay painting while blocking row taps.
        if (bottom > 0)
          Listener(
            behavior: HitTestBehavior.opaque,
            child: SizedBox(width: double.infinity, height: bottom),
          ),
      ],
    );
  }
}

/// An extended Scaffold exposes its measured floating bar height as bottom
/// MediaQuery padding. Preserve existing list margins, and keep the last item
/// above the bar without reserving or painting that space outside the scroll.
EdgeInsets adminNavigationListPadding(BuildContext context, EdgeInsets base) =>
    base.copyWith(bottom: base.bottom + MediaQuery.paddingOf(context).bottom);
