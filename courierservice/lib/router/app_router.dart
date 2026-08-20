import 'package:courierservice/auth/auth_provider.dart';
import 'package:courierservice/auth/screen/VerifyEmailScreen.dart';
import 'package:courierservice/auth/screen/forgot_password_screen.dart';
import 'package:courierservice/auth/screen/login_screen.dart';
import 'package:courierservice/auth/screen/reset_password_screen.dart';
import 'package:courierservice/customer/screens/book_parcel_screen.dart';
import 'package:courierservice/customer/screens/customer_dashboard_screen.dart';
import 'package:courierservice/customer/screens/customer_profile_screen.dart';
import 'package:courierservice/customer/screens/my_parcels_screen.dart';
import 'package:courierservice/customer/screens/parcel_detail_screen.dart';
import 'package:courierservice/customer/screens/register_screen.dart';
import 'package:courierservice/rider/screen/rider_dashboard_screen.dart';
import 'package:courierservice/rider/screen/rider_deliveries_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mirrors app.routes.ts + guards/auth-guard.ts + role-redirect component.
///
/// This app currently implements the CUSTOMER role end-to-end (matching the
/// "Auth + Customer module first" scope). AGENT/ADMIN/RIDER dashboards can
/// be added the same way: new screens under features/<role>/screens, and a
/// branch in [RoleRedirectScreen].
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';

    // Deep-link style routes with a path segment, e.g. /track/CM12345
    if (name.startsWith('/track/')) {
      final code = Uri.decodeComponent(name.substring('/track/'.length));
      return MaterialPageRoute(
        builder: (_) => ParcelDetailScreen(trackingCode: code),
        settings: settings,
      );
    }

    switch (name) {
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case '/forgot-password':
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case '/reset-password':
        final token = (settings.arguments as Map?)?['token'] as String?;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(token: token),
          settings: settings,
        );
      case '/verify-email':
        final token = (settings.arguments as Map?)?['token'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => VerifyEmailScreen(token: token),
          settings: settings,
        );
      case '/register':
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );

    // ── Customer (auth-guarded) ─────────────────────────
      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: CustomerDashboardScreen()),
          settings: settings,
        );
      case '/book-parcel':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: BookParcelScreen()),
          settings: settings,
        );
      case '/my-parcels':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: MyParcelsScreen()),
          settings: settings,
        );
      case '/profile':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: CustomerProfileScreen()),
          settings: settings,
        );

    // ── Rider (auth-guarded) ─────────────────────────────
      case '/rider/dashboard':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: RiderDashboardScreen()),
          settings: settings,
        );
      case '/rider/deliveries':
        return MaterialPageRoute(
          builder: (_) => const _RequireAuth(child: RiderDeliveriesScreen()),
          settings: settings,
        );

      case '/':
      default:
        return MaterialPageRoute(
          builder: (_) => const RoleRedirectScreen(),
          settings: settings,
        );
    }
  }
}

/// Mirrors components/auth/role-redirect/role-redirect.ts — decides where to
/// send the user based on session state + role.
class RoleRedirectScreen extends ConsumerWidget {
  const RoleRedirectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return authState.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => const LoginScreen(),
      data: (user) {
        if (user == null) return const LoginScreen();

        switch (user.role) {
          case 'CUSTOMER':
            return const CustomerDashboardScreen();
          case 'ADMIN':
          case 'AGENT':
          case 'RIDER':
            return const RiderDashboardScreen();
          // Not yet implemented in this module pass — see class doc.
            return Scaffold(
              appBar: AppBar(title: Text('${user.role} Dashboard')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'The ${user.role} dashboard is not built yet in this '
                        'Flutter conversion pass. The Customer module is fully '
                        'wired up — ask to have this role added next.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          default:
            return const LoginScreen();
        }
      },
    );
  }
}

/// Route guard: mirrors authGuard (canActivate) — redirects to /login if
/// there's no active session by the time this widget builds.
class _RequireAuth extends ConsumerWidget {
  const _RequireAuth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return authState.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => const LoginScreen(),
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context)
                .pushNamedAndRemoveUntil('/login', (route) => false);
          });
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return child;
      },
    );
  }
}
