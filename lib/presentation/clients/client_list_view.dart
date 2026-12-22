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
  const ClientListRowView(
    this.id,
    this.title,
    this.subtitle,
    this.badge,
    this.initials,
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
    final details = [
      if (client.phone.isNotEmpty) client.phone,
      if (client.bikeNumber.isNotEmpty) 'Bike: ${client.bikeNumber}',
    ];
    return ClientListRowView(
      client.id,
      title,
      details.isEmpty ? 'No bike assigned' : details.join(' • '),
      ClientStatusBadgeView.fromStatus(client.status),
      initials.isEmpty ? '?' : initials,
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
      ClientFilter.all => 'All clients',
      ClientFilter.dueSoon => 'Due soon',
      _ => filter.label,
    }, filter == selected),
];
