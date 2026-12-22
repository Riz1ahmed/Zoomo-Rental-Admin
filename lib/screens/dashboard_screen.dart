import 'bike_screens.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../models/client_notification.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../theme.dart';
import '../widgets/notification_tile.dart';
import 'client_list_screen.dart';
import 'login_screen.dart';
import 'notification_history_screen.dart';
import 'payment_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  final FirestoreService? firestore;

  const DashboardScreen({super.key, this.firestore});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final _firestore = widget.firestore ?? FirestoreService();
  late final _clients = _firestore.watchClients();

  Future<void> _logout() async {
    await Session.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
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
      body: StreamBuilder<List<ClientModel>>(
        stream: _clients,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final clients = snapshot.data!;
          final now = DateTime.now();
          final cardHeight = 94.0 * (MediaQuery.textScalerOf(context).scale(15) / 15).clamp(1.0, 2.0);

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
                  for (final filter in ClientFilter.values)
                    _SummaryCard(
                      label: filter == ClientFilter.all ? 'Total Clients' : filter.label,
                      value: clients.where((client) => filter.matches(client, now)).length,
                      color: switch (filter) {
                        ClientFilter.dueSoon => AppColors.warning,
                        ClientFilter.blocked => AppColors.danger,
                        ClientFilter.inactive => AppColors.textSecondary,
                        _ => AppColors.primary,
                      },
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ClientListScreen(initialFilter: filter),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.pedal_bike),
                label: const Text('Bikes'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => BikesScreen(firestore: _firestore),
                )),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Payment History'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => PaymentHistoryScreen(firestore: _firestore),
                )),
              ),
              const SizedBox(height: 10),
              _RecentNotifications(
                key: ValueKey(jsonEncode(clients.map((client) => client.id).toList()..sort())),
                clients: clients,
                firestore: _firestore,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecentNotifications extends StatefulWidget {
  final List<ClientModel> clients;
  final FirestoreService firestore;

  const _RecentNotifications({super.key, required this.clients, required this.firestore});

  @override
  State<_RecentNotifications> createState() => _RecentNotificationsState();
}

class _RecentNotificationsState extends State<_RecentNotifications> {
  late final _notifications = widget.firestore.watchRecentNotifications(
    widget.clients.map((client) => client.id).toList(),
  );

  @override
  Widget build(BuildContext context) {
    final names = {
      for (final client in widget.clients) client.id: notificationClientLabel(client),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Recent Messages', style: Theme.of(context).textTheme.titleMedium)),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationHistoryScreen()),
              ),
              child: const Text('View all'),
            ),
          ],
        ),
        StreamBuilder<List<ClientNotification>>(
          stream: _notifications,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Unable to load messages.');
            }
            if (!snapshot.hasData) {
              return const Padding(padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()));
            }
            final notifications = snapshot.data!;
            if (notifications.isEmpty) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No messages yet', style: TextStyle(color: AppColors.textSecondary)));
            }
            return Column(
              children: [
                for (final notification in notifications)
                  NotificationTile(notification: notification,
                    recipient: names[notification.clientId] ?? notification.deletedRecipientLabel),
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
                    child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, height: 1.1,
                            fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 6),
              Text('$value', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 32, height: 1,
                      fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
