import 'package:ebike_admin/core/errors/user_visible_error.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/utils/bike_id_utils.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/usecases/bike_usecases.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';

class BikeEditorState {
  final AsyncValue<void> saveRequest;
  final AsyncValue<bool>? idRequest;
  final String color;
  final BikeStatus status;
  const BikeEditorState({
    this.saveRequest = const AsyncData(null),
    this.idRequest,
    required this.color,
    required this.status,
  });

  bool get saving => saveRequest.isLoading;
  bool get idReadOnly => saving;
  bool get fieldsEnabled => !saving;
  bool get canSave => !saving && idRequest?.value != false;
  String get saveLabel => saving ? 'Saving…' : 'Save Bike';
  String? get error => saveRequest.hasError
      ? userErrorMessage(
          saveRequest.error,
          'Could not add the bike. Check your connection and try again.',
        )
      : null;
  String? get availability {
    final request = idRequest;
    if (request == null) return null;
    if (request.isLoading) return 'Checking availability…';
    if (request.hasError) {
      return 'Could not check availability. Check your connection.';
    }
    return request.value == true
        ? 'ID available'
        : 'Already exists. Please use a different ID.';
  }

  Color? get availabilityColor => switch (idRequest?.value) {
    true => Colors.green,
    false => Colors.red,
    null => null,
  };

  BikeEditorState copyWith({
    AsyncValue<void>? saveRequest,
    Object? idRequest = _unchanged,
    String? color,
    BikeStatus? status,
  }) => BikeEditorState(
    saveRequest: saveRequest ?? this.saveRequest,
    idRequest: identical(idRequest, _unchanged)
        ? this.idRequest
        : idRequest as AsyncValue<bool>?,
    color: color ?? this.color,
    status: status ?? this.status,
  );
}

const _unchanged = Object();
final bikeEditorProvider = NotifierProvider.autoDispose
    .family<BikeEditorNotifier, BikeEditorState, (Object, BikeRepository)>(
      BikeEditorNotifier.new,
    );

class BikeEditorNotifier extends Notifier<BikeEditorState> {
  final (Object, BikeRepository) args;
  BikeEditorNotifier(this.args);
  Timer? _timer;
  int _check = 0;
  BikeUseCases get useCases => BikeUseCases(args.$2);
  @override
  BikeEditorState build() {
    ref.onDispose(() => _timer?.cancel());
    return const BikeEditorState(color: 'black', status: BikeStatus.available);
  }

  String? validateId(String? value) => validateBikeId(value);

  void setColor(String value) => state = state.copyWith(color: value);
  void setStatus(BikeStatus value) => state = state.copyWith(status: value);
  void checkId(String value) {
    _timer?.cancel();
    final check = ++_check;
    if (validateId(value) != null) {
      state = state.copyWith(idRequest: null);
      return;
    }
    state = state.copyWith(idRequest: const AsyncLoading<bool>());
    _timer = Timer(const Duration(milliseconds: 450), () async {
      final result = await AsyncValue.guard(() => useCases.idAvailable(value));
      if (!ref.mounted || check != _check) return;
      state = state.copyWith(idRequest: result);
    });
  }

  Future<bool> save({required String id, required String notes}) async {
    if (state.saving) return false;
    final color = state.color, status = state.status;
    state = state.copyWith(saveRequest: const AsyncLoading<void>());
    final result = await AsyncValue.guard(
      () => useCases.create(id: id, color: color, status: status, notes: notes),
    );
    if (ref.mounted) state = state.copyWith(saveRequest: result);
    return !result.hasError;
  }
}
