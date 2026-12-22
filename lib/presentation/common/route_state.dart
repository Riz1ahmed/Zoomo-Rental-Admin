import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/bike.dart';

/// Small route-local selections (filter, month picker, etc.). An identity key
/// isolates concurrently opened routes; Riverpod disposes them on dismissal.
class RouteStateNotifier<T> extends Notifier<T> {
  final (Object, T) args;
  RouteStateNotifier(this.args);
  @override
  T build() => args.$2;
  void set(T value) => state = value;
}

final bikeStatusSelectionProvider = NotifierProvider.autoDispose
    .family<RouteStateNotifier<BikeStatus>, BikeStatus, (Object, BikeStatus)>(
      RouteStateNotifier<BikeStatus>.new,
    );
final stringSelectionProvider = NotifierProvider.autoDispose
    .family<RouteStateNotifier<String>, String, (Object, String)>(
      RouteStateNotifier<String>.new,
    );
final nullableStringSelectionProvider = NotifierProvider.autoDispose
    .family<RouteStateNotifier<String?>, String?, (Object, String?)>(
      RouteStateNotifier<String?>.new,
    );
final monthSelectionProvider = NotifierProvider.autoDispose
    .family<RouteStateNotifier<(int, int)>, (int, int), (Object, (int, int))>(
      RouteStateNotifier<(int, int)>.new,
    );
final paymentFilterProvider = NotifierProvider.autoDispose
    .family<
      RouteStateNotifier<(String?, String?)>,
      (String?, String?),
      (Object, (String?, String?))
    >(RouteStateNotifier<(String?, String?)>.new);
