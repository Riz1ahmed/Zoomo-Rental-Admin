import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../document_viewer_notifier.dart';

import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_header.dart';

/// Customer documents are uploaded as images. The viewer stays inside the app
/// and never writes a local file or opens another application.
class DocumentViewerScreen extends ConsumerStatefulWidget {
  final String label;
  final String url;
  final ImageProvider<Object> Function(String) imageProviderFactory;

  const DocumentViewerScreen({
    super.key,
    required this.label,
    required this.url,
    this.imageProviderFactory = NetworkImage.new,
  });

  @override
  ConsumerState<DocumentViewerScreen> createState() =>
      _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends ConsumerState<DocumentViewerScreen> {
  final _instance = Object();
  late final _provider = documentViewerProvider((
    _instance,
    widget.url,
    widget.imageProviderFactory,
  ));

  void _retry() => ref.read(_provider.notifier).retry();

  Widget _loading([double? progress]) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(value: progress),
        const SizedBox(height: 12),
        const Text('Loading document…'),
      ],
    ),
  );

  Widget _error({required bool retryable}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.broken_image_outlined,
            size: 44,
            color: RentalDesign.muted,
          ),
          const SizedBox(height: 12),
          const Text(
            'Unable to open document',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            retryable
                ? 'Check your connection or try again.'
                : 'This document link is not supported.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: RentalDesign.muted),
          ),
          if (retryable) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: _retry, child: const Text('Retry')),
          ],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    return Scaffold(
      backgroundColor: RentalDesign.background,
      appBar: RentalHeader(title: widget.label, showBack: true),
      body: SafeArea(
        child: state.image == null
            ? _error(retryable: false)
            : Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Text(
                      'Pinch to zoom and drag to move',
                      style: TextStyle(color: RentalDesign.muted),
                    ),
                  ),
                  Expanded(
                    child: InteractiveViewer(
                      key: ValueKey(state.attempt),
                      minScale: 1,
                      maxScale: 5,
                      child: SizedBox.expand(
                        child: Image(
                          image: state.image!,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          semanticLabel: widget.label,
                          frameBuilder: (context, child, frame, synchronous) =>
                              synchronous || frame != null ? child : _loading(),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            final total = progress.expectedTotalBytes;
                            return _loading(
                              total == null || total <= 0
                                  ? null
                                  : (progress.cumulativeBytesLoaded / total)
                                        .clamp(0, 1)
                                        .toDouble(),
                            );
                          },
                          errorBuilder: (context, error, stack) =>
                              _error(retryable: true),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
