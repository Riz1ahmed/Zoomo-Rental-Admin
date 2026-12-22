import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/presentation/common/theme.dart';

class ClientStatusBadgeView {
  final String label;
  final Color color;
  const ClientStatusBadgeView(this.label, this.color);
  factory ClientStatusBadgeView.fromStatus(ClientStatus status) =>
      switch (status) {
        ClientStatus.inactive => const ClientStatusBadgeView(
          'Inactive',
          AppColors.textSecondary,
        ),
        ClientStatus.active => const ClientStatusBadgeView(
          'Active',
          AppColors.primary,
        ),
        ClientStatus.blocked => const ClientStatusBadgeView(
          'Blocked',
          AppColors.danger,
        ),
        ClientStatus.pendingConfirmation => const ClientStatusBadgeView(
          'Needs Confirmation',
          AppColors.warning,
        ),
        ClientStatus.pendingInfo => const ClientStatusBadgeView(
          'Info Pending',
          AppColors.textSecondary,
        ),
      };
}

/// All row text and status styling are prepared outside the widget.
class ClientListRowView {
  final String id, title, subtitle;
  final ClientStatusBadgeView badge;
  const ClientListRowView(this.id, this.title, this.subtitle, this.badge);
  factory ClientListRowView.fromClient(ClientModel client) => ClientListRowView(
    client.id,
    client.fullName.isEmpty ? client.username : client.fullName,
    [
      if (client.phone.isNotEmpty) client.phone,
      if (client.bikeNumber.isNotEmpty) 'Bike: ${client.bikeNumber}',
    ].join(' • '),
    ClientStatusBadgeView.fromStatus(client.status),
  );
}
