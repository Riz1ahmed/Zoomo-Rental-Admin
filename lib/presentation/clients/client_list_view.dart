import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';

class ClientStatusBadgeView {
  final String label;
  final Color color;
  final Color background;
  const ClientStatusBadgeView(
    this.label,
    this.color, [
    this.background = RentalDesign.border,
  ]);
  factory ClientStatusBadgeView.fromStatus(ClientStatus status) =>
      switch (status) {
        ClientStatus.inactive => const ClientStatusBadgeView(
          'Inactive',
          AppColors.textSecondary,
        ),
        ClientStatus.active => const ClientStatusBadgeView(
          'Active',
          AppColors.primary,
          RentalDesign.greenTint,
        ),
        ClientStatus.blocked => const ClientStatusBadgeView(
          'Blocked',
          AppColors.danger,
          RentalDesign.dangerTint,
        ),
        ClientStatus.pendingConfirmation => const ClientStatusBadgeView(
          'Needs Confirmation',
          AppColors.warning,
          RentalDesign.warningTint,
        ),
        ClientStatus.pendingInfo => const ClientStatusBadgeView(
          'Info Pending',
          AppColors.textSecondary,
        ),
      };
}

/// All row text and status styling are prepared outside the widget.
class ClientListRowView {
  final String id, title, subtitle, initials;
  final ClientStatusBadgeView badge;
  final bool usernameOnly;
  const ClientListRowView(
    this.id,
    this.title,
    this.subtitle,
    this.badge,
    this.initials,
    this.usernameOnly,
  );
  factory ClientListRowView.fromClient(ClientModel client) {
    final title = client.fullName.isEmpty ? client.username : client.fullName;
    final parts = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final initials = parts
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    return ClientListRowView(
      client.id,
      client.fullName.isEmpty ? usernameDisplay(client.username) : title,
      client.bikeNumber.trim(),
      ClientStatusBadgeView.fromStatus(client.status),
      initials.isEmpty ? '?' : initials,
      client.fullName.isEmpty,
    );
  }
}

class ClientFilterChipView {
  final ClientFilter filter;
  final String label;
  final bool selected;
  const ClientFilterChipView(this.filter, this.label, this.selected);
}

List<ClientFilterChipView> clientFilterChips(ClientFilter selected) => [
  for (final filter in ClientFilter.values)
    ClientFilterChipView(filter, switch (filter) {
      ClientFilter.all => 'All riders',
      ClientFilter.dueSoon => 'Due soon',
      _ => filter.label,
    }, filter == selected),
];
