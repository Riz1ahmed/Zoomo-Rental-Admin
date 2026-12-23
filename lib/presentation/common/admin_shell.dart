import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'widgets/admin_bottom_safe_area.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';
import 'package:ebike_admin/presentation/clients/client_list_screen.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_navigation.dart';

import 'rental_design.dart';
import 'widgets/sliding_tab_body.dart';

typedef AdminShellState = ({
  AdminTab tab,
  ClientFilter clientFilter,
  bool fromDashboard,
});
final adminShellProvider = NotifierProvider.autoDispose
    .family<AdminShellNotifier, AdminShellState, (Object, AdminTab)>(
      AdminShellNotifier.new,
    );

class AdminShellNotifier extends Notifier<AdminShellState> {
  final (Object, AdminTab) args;
  AdminShellNotifier(this.args);
  @override
  AdminShellState build() =>
      (tab: args.$2, clientFilter: ClientFilter.all, fromDashboard: false);
  void select(AdminTab tab) {
    if (tab == state.tab) return;
    state = (tab: tab, clientFilter: ClientFilter.all, fromDashboard: false);
  }

  void openClients(ClientFilter filter) => state = (
    tab: AdminTab.clients,
    clientFilter: filter,
    fromDashboard: true,
  );
  void backToDashboard() => state = (
    tab: AdminTab.home,
    clientFilter: ClientFilter.all,
    fromDashboard: false,
  );
}

/// Owns one persistent bottom bar; tab changes replace only its body.
/// Detail/editor routes still use the root Navigator and normal transitions.
class AdminShell extends ConsumerStatefulWidget {
  static const routeName = '/admin-shell';
  final AdminRepository? firestore;
  final AdminTab initialTab;
  const AdminShell({
    super.key,
    this.firestore,
    this.initialTab = AdminTab.home,
  });
  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  final _instance = Object();
  late final AdminRepository _repository =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  late final _provider = adminShellProvider((_instance, widget.initialTab));
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final notifier = ref.read(_provider.notifier);
    final page = switch (state.tab) {
      AdminTab.home => DashboardScreen(
        firestore: _repository,
        showNavigation: false,
        onClientFilter: notifier.openClients,
      ),
      AdminTab.clients => ClientListScreen(
        key: ValueKey(state.clientFilter),
        firestore: _repository,
        showNavigation: false,
        initialFilter: state.clientFilter,
      ),
      AdminTab.bikes => BikesScreen(
        firestore: _repository,
        showNavigation: false,
      ),
      AdminTab.payments => PaymentHistoryScreen(
        firestore: _repository,
        showNavigation: false,
      ),
    };
    return PopScope(
      canPop: !state.fromDashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && state.fromDashboard) notifier.backToDashboard();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          // The card itself is opaque, but scrolling content should remain
          // visible through its outer margins and rounded corners.
          extendBody: true,
          backgroundColor: RentalDesign.background,
          body: SlidingTabBody(
            index: state.tab.index,
            pageIdentity: (state.tab, state.clientFilter),
            page: page,
          ),
          bottomNavigationBar: AdminNavigation(
            repository: _repository,
            selected: state.tab,
            onSelected: notifier.select,
            extendIntoSystemArea: AdminBottomSafeArea.extendsBottomOf(context),
          ),
        ),
      ),
    );
  }
}
