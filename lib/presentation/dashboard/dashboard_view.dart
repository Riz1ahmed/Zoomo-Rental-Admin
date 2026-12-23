import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:ebike_admin/presentation/messages/message_history_view.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/auth_usecases.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';

class DashboardSummaryView {
  final ClientFilter filter;
  final String label;
  final int value;
  final Color color, background, labelColor, arrowColor;
  final String subtitle;
  final bool isArchive;
  const DashboardSummaryView(
    this.filter,
    this.label,
    this.value,
    this.color,
    this.background,
    this.labelColor,
    this.arrowColor,
    this.subtitle,
    this.isArchive,
  );
  factory DashboardSummaryView.of(ClientFilter filter, int value) {
    final (
      label,
      subtitle,
      color,
      background,
      labelColor,
      arrowColor,
      archive,
    ) = switch (filter) {
      ClientFilter.all => (
        'Total Riders',
        'View all',
        Colors.white,
        RentalDesign.ink,
        const Color(0xFFC7CBC2),
        RentalDesign.lime,
        false,
      ),
      ClientFilter.active => (
        'Active',
        'Active riders',
        RentalDesign.ink,
        RentalDesign.lime,
        RentalDesign.ink,
        RentalDesign.ink,
        false,
      ),
      ClientFilter.dueSoon => (
        'Payment Due Soon',
        'Next 3 days',
        AppColors.warning,
        RentalDesign.surface,
        RentalDesign.muted,
        RentalDesign.muted,
        false,
      ),
      ClientFilter.blocked => (
        'Blocked',
        'Blocked riders',
        AppColors.danger,
        RentalDesign.surface,
        RentalDesign.muted,
        RentalDesign.muted,
        false,
      ),
      ClientFilter.inactive => (
        'Inactive riders',
        'View archived accounts',
        RentalDesign.muted,
        RentalDesign.surface,
        RentalDesign.ink,
        RentalDesign.muted,
        true,
      ),
    };
    return DashboardSummaryView(
      filter,
      label,
      value,
      color,
      background,
      labelColor,
      arrowColor,
      subtitle,
      archive,
    );
  }
}

class DashboardView {
  final List<DashboardSummaryView> summaries;
  List<DashboardSummaryView> get metricCards =>
      summaries.where((s) => !s.isArchive).toList(growable: false);
  DashboardSummaryView get archiveCard =>
      summaries.firstWhere((s) => s.isArchive);
  final List<String> clientIds;
  final Map<String, RiderIdentity> clientNames;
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
        DashboardSummaryView.of(
          filter,
          clients.where((client) => filter.matches(client, now)).length,
        ),
    ];
    return DashboardView(
      List.unmodifiable(summaries),
      List.unmodifiable(ids),
      Map.unmodifiable({
        for (final client in clients)
          client.id: RiderIdentity(client.fullName, client.username),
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
      ((AdminRepository, List<String>), Map<String, RiderIdentity>)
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
