import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/store_select_screen.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/auth_choice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/business_products_screen.dart'; 


void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..loadSession(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickCart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF8BBD0)),
        scaffoldBackgroundColor: const Color(0xFFFFF1F6),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        StoreSelectScreen.route: (_) => const StoreSelectScreen(),
        HomeScreen.route: (_) => const HomeScreen(),
        LoginScreen.route: (_) => const LoginScreen(),
        CartScreen.route: (_) => const CartScreen(),
        OrdersScreen.route: (_) => const OrdersScreen(),
        AuthChoiceScreen.route: (_) => const AuthChoiceScreen(),
        ProfileScreen.route: (_) => const ProfileScreen(),
        '/edit-profile': (_) => const EditProfileScreen(),
        BusinessProductsScreen.route: (_) => const BusinessProductsScreen(),
      },
    );
  }
}
