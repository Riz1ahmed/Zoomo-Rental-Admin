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
  final bool editing;
  final String color;
  final BikeStatus status;
  const BikeEditorState({
    this.saveRequest = const AsyncData(null),
    this.idRequest,
    required this.editing,
    required this.color,
    required this.status,
  });

  bool get saving => saveRequest.isLoading;
  bool get idReadOnly => editing || saving;
  String get title => editing ? 'Edit Bike' : 'Add Bike';
  bool get statusReadOnly => status == BikeStatus.rented;
  bool get fieldsEnabled => !saving;
  bool get canSave => !saving && idRequest?.value != false;
  String get saveLabel => saving ? 'Saving…' : 'Save Bike';
  String? get error => saveRequest.hasError ? '${saveRequest.error}' : null;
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
    editing: editing,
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
    .family<
      BikeEditorNotifier,
      BikeEditorState,
      (Object, BikeRepository, Bike?)
    >(BikeEditorNotifier.new);

class BikeEditorNotifier extends Notifier<BikeEditorState> {
  final (Object, BikeRepository, Bike?) args;
  BikeEditorNotifier(this.args);
  Timer? _timer;
  int _check = 0;
  BikeUseCases get useCases => BikeUseCases(args.$2);
  @override
  BikeEditorState build() {
    ref.onDispose(() => _timer?.cancel());
    return BikeEditorState(
      editing: args.$3 != null,
      color: args.$3?.color ?? 'black',
      status: args.$3?.status ?? BikeStatus.available,
    );
  }

  String? validateId(String? value) => validateBikeId(value);
  String? validateBattery(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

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

  Future<bool> save({
    required String id,
    required String mainBatteryId,
    required String notes,
  }) async {
    if (state.saving) return false;
    final color = state.color, status = state.status;
    state = state.copyWith(saveRequest: const AsyncLoading<void>());
    final result = await AsyncValue.guard(
      () => useCases.save(
        original: args.$3,
        id: id,
        color: color,
        mainBatteryId: mainBatteryId,
        status: status,
        notes: notes,
      ),
    );
    if (ref.mounted) state = state.copyWith(saveRequest: result);
    return !result.hasError;
  }
}
