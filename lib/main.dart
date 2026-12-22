import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'models/menu_package_model.dart';
import 'models/reservation_model.dart';
import 'providers/app_provider.dart';
import 'screens/admin/admin_package_form_screen.dart';
import 'screens/admin/admin_shell_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/guest/guest_home_screen.dart';
import 'screens/user/booking_confirmed_screen.dart';
import 'screens/user/booking_form_screen.dart';
import 'screens/user/booking_summary_screen.dart';
import 'screens/user/modify_reservation_screen.dart';
import 'screens/user/user_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appProvider = AppProvider();
  await appProvider.initialize();

  runApp(
    ChangeNotifierProvider.value(
      value: appProvider,
      child: const VeloraAurelleApp(),
    ),
  );
}

class VeloraAurelleApp extends StatelessWidget {
  const VeloraAurelleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const GuestHomeScreen(),
        ),
        GoRoute(
          path: '/role-select',
          builder: (context, state) => const RoleSelectionScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) {
            final role = state.uri.queryParameters['role'] ?? 'customer';
            return RegisterScreen(role: role);
          },
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/user',
          builder: (context, state) {
            final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
            return UserShellScreen(initialIndex: tab);
          },
        ),
        GoRoute(
          path: '/book',
          builder: (context, state) {
            final pkg = state.extra as MenuPackageModel;
            return BookingFormScreen(initialPackage: pkg);
          },
        ),
        GoRoute(
          path: '/booking-summary',
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return BookingSummaryScreen(bookingData: data);
          },
        ),
        GoRoute(
          path: '/booking-confirmed',
          builder: (context, state) {
            final res = state.extra as ReservationModel;
            return BookingConfirmedScreen(reservation: res);
          },
        ),
        GoRoute(
          path: '/modify-reservation',
          builder: (context, state) {
            final res = state.extra as ReservationModel;
            return ModifyReservationScreen(reservation: res);
          },
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminShellScreen(),
        ),
        GoRoute(
          path: '/admin/package-form',
          builder: (context, state) {
            final pkg = state.extra as MenuPackageModel?;
            return AdminPackageFormScreen(existingPackage: pkg);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Velora Aurelle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
