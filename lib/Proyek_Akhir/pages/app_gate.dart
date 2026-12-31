import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'admin_dashboard_page.dart';
import 'login_page.dart';
import 'user_dashboard_page.dart';

class AppGate extends StatelessWidget {
  const AppGate({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final user = appState.currentUser;
        if (user == null) return LoginPage(appState: appState);
        if (user.isAdmin) return AdminDashboardPage(appState: appState);
        return UserDashboardPage(appState: appState);
      },
    );
  }
}
