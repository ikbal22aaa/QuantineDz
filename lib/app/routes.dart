import 'package:flutter/material.dart';
import 'package:cantine_universitaire/features/auth/presentation/screens/login_screen.dart';
import 'package:cantine_universitaire/features/auth/presentation/screens/register_screen.dart';
import 'package:cantine_universitaire/features/home/presentation/screens/home_screen.dart';
import 'package:cantine_universitaire/features/home/presentation/screens/demo_home_screen.dart';
import 'package:cantine_universitaire/features/crowd_level/presentation/screens/crowd_screen.dart';
import 'package:cantine_universitaire/features/menu/presentation/screens/menu_screen.dart';
import 'package:cantine_universitaire/features/pre_order/presentation/screens/order_screen.dart';
import 'package:cantine_universitaire/features/pre_order/presentation/screens/order_history_screen.dart';
import 'package:cantine_universitaire/features/payment/presentation/screens/checkout_screen.dart';
import 'package:cantine_universitaire/features/payment/presentation/screens/payment_success_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/';
  static const String register = '/register';
  static const String home = '/home';
  static const String demoHome = '/demo';
  static const String crowdLevels = '/crowd-levels';
  static const String menu = '/menu';
  static const String preOrder = '/pre-order';
  static const String orderHistory = '/order-history';
  static const String checkout = '/checkout';
  static const String paymentSuccess = '/payment-success';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case demoHome:
        return MaterialPageRoute(builder: (_) => const DemoHomeScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case crowdLevels:
        return MaterialPageRoute(builder: (_) => const CrowdScreen());
      case menu:
        return MaterialPageRoute(builder: (_) => const MenuScreen());
      case preOrder:
        return MaterialPageRoute(builder: (_) => const OrderScreen());
      case orderHistory:
        return MaterialPageRoute(builder: (_) => const OrderHistoryScreen());
      case checkout:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(orderArgs: args),
        );
      case paymentSuccess:
        return MaterialPageRoute(builder: (_) => const PaymentSuccessScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
