import 'package:ebike_admin/presentation/dashboard/dashboard_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';

import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/messages/widgets/notification_tile.dart';
import 'package:ebike_admin/presentation/clients/client_list_screen.dart';
import 'package:ebike_admin/presentation/auth/login_screen.dart';
import 'package:ebike_admin/presentation/messages/notification_history_screen.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final AdminRepository? firestore;

  const DashboardScreen({super.key, this.firestore});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late final AdminRepository _firestore =
      widget.firestore ?? ref.read(adminRepositoryProvider);

  Future<void> _logout() async {
    await ref.read(dashboardLogoutProvider(_firestore)).logout();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Consumer(
        builder: (context, ref, _) {
          final snapshot = ref.watch(dashboardViewProvider(_firestore));
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }
          final view = snapshot.value!;
          final cardHeight =
              94.0 *
              (MediaQuery.textScalerOf(context).scale(15) / 15).clamp(1.0, 2.0);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: cardHeight,
                children: [
                  for (final summary in view.summaries)
                    _SummaryCard(
                      label: summary.label,
                      value: summary.value,
                      color: summary.color,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ClientListScreen(
                            initialFilter: summary.filter,
                            firestore: _firestore,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.pedal_bike),
                label: const Text('Bikes'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BikesScreen(firestore: _firestore),
                  ),
                ),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Payment History'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PaymentHistoryScreen(firestore: _firestore),
                  ),
                ),
              ),
              const SizedBox(height: 10),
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
                'Recent Messages',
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
  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$value',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 32,
                  height: 1,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
