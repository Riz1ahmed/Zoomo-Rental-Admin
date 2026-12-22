import 'dart:async';
import 'dart:ui' as ui;

import 'package:ebike_admin/presentation/clients/widgets/document_viewer_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Synthetic controlled image stream; no network or private document data.
class _TestImage extends ImageProvider<_TestImage> {
  final result = Completer<ImageInfo>();
  @override
  Future<_TestImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);
  @override
  ImageStreamCompleter loadImage(_TestImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(result.future);
}

void main() {
  testWidgets(
    'Viewer loads a synthetic image, supports zoom and retries private errors',
    (tester) async {
      final pending = _TestImage();
      final successful = _TestImage();
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: DocumentViewerScreen(
              label: 'Passport Copy',
              url: 'https://example.invalid/synthetic.jpg',
              imageProviderFactory: (_) =>
                  attempts++ == 0 ? pending : successful,
            ),
          ),
        ),
      );
      expect(find.text('Passport Copy'), findsOneWidget);
      expect(find.text('Loading document…'), findsOneWidget);
      pending.result.completeError(
        StateError('private synthetic URL must not be shown'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unable to open document'), findsOneWidget);
      expect(
        find.text('private synthetic URL must not be shown'),
        findsNothing,
      );
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(attempts, 2);
      expect(find.text('Loading document…'), findsOneWidget);

      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawRect(
        const ui.Rect.fromLTWH(0, 0, 32, 32),
        ui.Paint()..color = const Color(0xFF334455),
      );
      final picture = recorder.endRecording();
      successful.result.complete(ImageInfo(image: picture.toImageSync(32, 32)));
      picture.dispose();
      await tester.pumpAndSettle();
      expect(find.text('Loading document…'), findsNothing);
      expect(find.text('Unable to open document'), findsNothing);
      final zoom = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      expect(zoom.minScale, 1);
      expect(zoom.maxScale, greaterThan(1));
      expect(zoom.panEnabled, isTrue);
      expect(zoom.scaleEnabled, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'Viewer rejects unsupported URL without calling network provider',
    (tester) async {
      var requests = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: DocumentViewerScreen(
              label: 'Proof of Address',
              url: 'file:///synthetic.png',
              imageProviderFactory: (_) {
                requests++;
                return _TestImage();
              },
            ),
          ),
        ),
      );
      expect(find.text('Unable to open document'), findsOneWidget);
      expect(find.text('This document link is not supported.'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(requests, 0);
    },
  );
}
