import 'package:ebike_admin/presentation/common/widgets/cycle_admin_logo.dart';
import 'package:ebike_admin/presentation/common/widgets/confirmation_dialog.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_navigation.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_header.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_surface.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';

import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_bottom_safe_area.dart';
import 'package:ebike_admin/presentation/messages/widgets/notification_tile.dart';
import 'package:ebike_admin/presentation/clients/client_list_screen.dart';
import 'package:ebike_admin/presentation/auth/login_screen.dart';
import 'package:ebike_admin/presentation/messages/notification_history_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final AdminRepository? firestore;
  final bool showNavigation;
  final ValueChanged<ClientFilter>? onClientFilter;

  const DashboardScreen({
    super.key,
    this.firestore,
    this.showNavigation = true,
    this.onClientFilter,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late final AdminRepository _firestore =
      widget.firestore ?? ref.read(adminRepositoryProvider);

  Future<void> _logout() async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Log out?',
      message: 'Are you sure you want to log out?',
      confirmLabel: 'Log out',
    );
    if (!mounted || confirmed != true) return;
    await ref.read(dashboardLogoutProvider(_firestore)).logout();
    if (!mounted) return;
    ref.invalidate(adminGestureProtectionProvider);
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: widget.showNavigation,
      appBar: RentalHeader(
        title: 'Dashboard',
        subtitle: 'Cycle Admin',
        titleLeading: const CycleAdminLogo(size: 48),
        action: OutlinedButton(
          onPressed: _logout,
          child: const Text('Log out'),
        ),
      ),
      bottomNavigationBar: widget.showNavigation
          ? AdminNavigation(repository: _firestore, selected: AdminTab.home)
          : null,
      body: Consumer(
        builder: (context, ref, _) {
          final snapshot = ref.watch(dashboardViewProvider(_firestore));
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load riders.'));
          }
          if (!snapshot.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }
          final view = snapshot.value!;
          final cardHeight =
              96.0 *
              (MediaQuery.textScalerOf(context).scale(15) / 15).clamp(1.0, 2.0);
          void open(DashboardSummaryView summary) {
            if (widget.onClientFilter != null) {
              widget.onClientFilter!(summary.filter);
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ClientListScreen(
                  initialFilter: summary.filter,
                  firestore: _firestore,
                ),
              ),
            );
          }

          return ListView(
            padding: adminNavigationListPadding(
              context,
              const EdgeInsets.fromLTRB(20, 4, 20, 12),
            ),
            children: [
              GridView.count(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: cardHeight,
                children: [
                  for (final summary in view.metricCards)
                    _SummaryCard(view: summary, onTap: () => open(summary)),
                ],
              ),
              const SizedBox(height: 10),
              _ArchiveCard(
                view: view.archiveCard,
                onTap: () => open(view.archiveCard),
              ),
              const SizedBox(height: 8),
              _RecentNotifications(
                key: ValueKey(view.messageScopeKey),
                view: view,
                firestore: _firestore,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecentNotifications extends ConsumerStatefulWidget {
  final DashboardView view;
  final AdminRepository firestore;

  const _RecentNotifications({
    super.key,
    required this.view,
    required this.firestore,
  });

  @override
  ConsumerState<_RecentNotifications> createState() =>
      _RecentNotificationsState();
}

class _RecentNotificationsState extends ConsumerState<_RecentNotifications> {
  late final _args = (widget.firestore, widget.view.clientIds);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent messages',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      NotificationHistoryScreen(firestore: widget.firestore),
                ),
              ),
              child: const Text('View all'),
            ),
          ],
        ),
        Consumer(
          builder: (context, ref, _) {
            final snapshot = ref.watch(
              dashboardRecentViewProvider((_args, widget.view.clientNames)),
            );
            if (snapshot.hasError) {
              return const Text('Unable to load messages.');
            }
            if (!snapshot.hasValue) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final notifications = snapshot.value!;
            if (notifications.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No messages yet',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            return Column(
              children: [
                for (final notification in notifications)
                  NotificationTile.view(view: notification),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final DashboardSummaryView view;
  final VoidCallback onTap;
  const _SummaryCard({required this.view, required this.onTap});
  @override
  Widget build(BuildContext context) => RentalSurface(
    color: view.background,
    radius: 18,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                view.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: view.labelColor,
                  fontSize: 15,
                  height: 1.03,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${view.value}',
                style: TextStyle(
                  color: view.color,
                  fontSize: 29,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                view.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: view.labelColor, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 3),
        Icon(Icons.chevron_right, size: 22, color: view.arrowColor),
      ],
    ),
  );
}

class _ArchiveCard extends StatelessWidget {
  final DashboardSummaryView view;
  final VoidCallback onTap;
  const _ArchiveCard({required this.view, required this.onTap});
  @override
  Widget build(BuildContext context) => RentalSurface(
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                view.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                view.subtitle,
                style: const TextStyle(fontSize: 12, color: RentalDesign.muted),
              ),
            ],
          ),
        ),
        Text(
          '${view.value}',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: view.color,
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, color: view.arrowColor, size: 18),
      ],
    ),
  );
}
