import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/client_notification.dart';
import '../theme.dart';

class NotificationTile extends StatelessWidget {
  final ClientNotification notification;
  final String recipient;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.recipient,
  });

  void _showDetails(BuildContext context, DateTime? timestamp) {
    final sentAt = timestamp == null
        ? 'Time unavailable'
        : DateFormat('dd MMM yyyy, HH:mm').format(timestamp);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(notification.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('To: $recipient',
                style: const TextStyle(color: AppColors.primary)),
            const SizedBox(height: 4),
            Text(sentAt,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            if (notification.message.isNotEmpty) ...[
              const SizedBox(height: 16),
              SelectableText(notification.message),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timestamp = notification.createdAt?.toDate();
    final date = timestamp == null
        ? 'No date'
        : DateFormat('dd/MM/yy').format(timestamp);
    final time =
        timestamp == null ? null : DateFormat('HH:mm').format(timestamp);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDetails(context, timestamp),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(date,
                          maxLines: 1,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ),
                    if (time != null) ...[
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(time,
                            maxLines: 1,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 36, color: AppColors.border),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notification.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text('To: $recipient',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.primary, fontSize: 12)),
                    if (notification.message.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(notification.message,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
