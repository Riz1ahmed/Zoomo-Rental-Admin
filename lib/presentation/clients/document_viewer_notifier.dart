import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef DocumentViewerArgs = (
  Object,
  String,
  ImageProvider<Object> Function(String),
);

class DocumentViewerState {
  final ImageProvider<Object>? image;
  final int attempt;
  const DocumentViewerState(this.image, [this.attempt = 0]);
}

final documentViewerProvider = NotifierProvider.autoDispose
    .family<DocumentViewerNotifier, DocumentViewerState, DocumentViewerArgs>(
      DocumentViewerNotifier.new,
    );

class DocumentViewerNotifier extends Notifier<DocumentViewerState> {
  final DocumentViewerArgs args;
  DocumentViewerNotifier(this.args);
  Uri? _uri;
  ImageProvider<Object>? _current;
  bool _retrying = false;

  Uri? _validUri(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? uri
        : null;
  }

  @override
  DocumentViewerState build() {
    _uri = _validUri(args.$2);
    _current = _uri == null ? null : args.$3(_uri.toString());
    ref.onDispose(() => unawaited(_evict(_current)));
    return DocumentViewerState(_current);
  }

  /// Clear this sensitive image from the in-memory Flutter image cache
  /// when leaving the viewer or retrying. No disk cache is used.
  Future<void> _evict(ImageProvider<Object>? provider) async {
    try {
      await provider?.evict();
    } catch (_) {
      // Never include a private download URL in error feedback or logs.
    }
  }

  Future<void> retry() async {
    if (_uri == null || _retrying) return;
    _retrying = true;
    try {
      await _evict(_current);
      if (!ref.mounted) return;
      _current = args.$3(_uri.toString());
      state = DocumentViewerState(_current, state.attempt + 1);
    } finally {
      _retrying = false;
    }
  }
}
