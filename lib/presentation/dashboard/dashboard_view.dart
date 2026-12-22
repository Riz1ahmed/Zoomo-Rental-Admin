import 'package:ebike_admin/presentation/messages/message_history_view.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/auth_usecases.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';

class DashboardSummaryView {
  final ClientFilter filter;
  final String label;
  final int value;
  final Color color;
  const DashboardSummaryView(this.filter, this.label, this.value, this.color);
}

class DashboardView {
  final List<DashboardSummaryView> summaries;
  final List<String> clientIds;
  final Map<String, String> clientNames;
  final String messageScopeKey;
  const DashboardView(
    this.summaries,
    this.clientIds,
    this.clientNames,
    this.messageScopeKey,
  );

  factory DashboardView.fromClients(List<ClientModel> clients, DateTime now) {
    final ids = clients.map((c) => c.id).toList(growable: false);
    final summaries = [
      for (final filter in ClientFilter.values)
        DashboardSummaryView(
          filter,
          filter == ClientFilter.all ? 'Total Clients' : filter.label,
          clients.where((client) => filter.matches(client, now)).length,
          switch (filter) {
            ClientFilter.dueSoon => AppColors.warning,
            ClientFilter.blocked => AppColors.danger,
            ClientFilter.inactive => AppColors.textSecondary,
            _ => AppColors.primary,
          },
        ),
    ];
    return DashboardView(
      List.unmodifiable(summaries),
      List.unmodifiable(ids),
      Map.unmodifiable({
        for (final client in clients)
          client.id: notificationClientLabel(client),
      }),
      jsonEncode([...ids]..sort()),
    );
  }
}

final dashboardViewProvider = Provider.autoDispose
    .family<AsyncValue<DashboardView>, AdminRepository>(
      (ref, repo) => ref
          .watch(clientsProvider(repo))
          .whenData(
            (clients) => DashboardView.fromClients(clients, DateTime.now()),
          ),
    );
final dashboardLogoutProvider = Provider.autoDispose
    .family<AuthUseCases, AdminRepository>(
      (ref, repo) => AuthUseCases(repo, ref.watch(sessionRepositoryProvider)),
    );

final dashboardRecentViewProvider = Provider.autoDispose
    .family<
      AsyncValue<List<NotificationTileView>>,
      ((AdminRepository, List<String>), Map<String, String>)
    >(
      (ref, args) => ref
          .watch(recentMessagesProvider(args.$1))
          .whenData(
            (items) => items
                .map(
                  (item) => NotificationTileView.forClientNames(item, args.$2),
                )
                .toList(growable: false),
          ),
    );
