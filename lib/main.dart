import 'package:flutter/material.dart';
import 'models/models.dart';
import 'screens/admin/admin_main_screen.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/customer/customer_main_screen.dart';
import 'screens/owner/owner_main_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KlinikOtoApp());
}

class KlinikOtoApp extends StatefulWidget {
  final KlinikOtoState? initialState;

  const KlinikOtoApp({super.key, this.initialState});

  @override
  State<KlinikOtoApp> createState() => _KlinikOtoAppState();
}

class _KlinikOtoAppState extends State<KlinikOtoApp> {
  late final KlinikOtoState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.initialState ?? KlinikOtoState();
  }

  @override
  void dispose() {
    if (widget.initialState == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KlinikOtoScope(
      state: _state,
      child: MaterialApp(
        title: 'KlinikOto',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _RootRouter(),
      ),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final state = KlinikOtoScope.of(context);
    final user = state.currentUser;
    if (user == null) {
      return const LoginScreen();
    }
    if (user.role == UserRole.owner) {
      return const OwnerMainScreen();
    }
    if (user.role == UserRole.admin) {
      return const AdminMainScreen();
    }
    return const CustomerMainScreen();
  }
}
