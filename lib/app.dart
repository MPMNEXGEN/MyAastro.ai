import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'screens/ai_astrologer_directory_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/admin_pricing_screen.dart';
import 'screens/consult_screen.dart';
import 'screens/home_screen.dart';
import 'screens/horoscope_screen.dart';
import 'screens/kundli_input_screen.dart';
import 'screens/kundli_result_screen.dart';
import 'screens/kundli_matching_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/panchang_screen.dart';
import 'screens/payment_checkout_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/kyc_screen.dart';

class MyAstroApp extends StatelessWidget {
  const MyAstroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyAstro AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const OnboardingScreen(),
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('bn'),
        Locale('te'),
        Locale('mr'),
        Locale('ta'),
        Locale('gu'),
        Locale('ur'),
        Locale('kn'),
        Locale('ml'),
        Locale('or'),
        Locale('pa'),
        Locale('sa'),
        Locale('as'),
        Locale('ne'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeShell(),
        '/kundli-input': (_) => const KundliInputScreen(),
        '/horoscope': (_) => const HoroscopeScreen(),
        '/panchang': (_) => const PanchangScreen(),
        '/consult': (_) => const ConsultScreen(),
        '/ai-chat': (_) => const AIChatScreen(),
        '/astrologers': (_) => const AIAstrologerDirectoryScreen(),
        '/payment': (_) => const PaymentCheckoutScreen(serviceId: 'consult'),
        '/settings': (_) => const SettingsScreen(),
        '/kyc': (_) => const KycScreen(),
        '/admin': (_) => const AdminPricingScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _selectPage(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onNavigate: _selectPage,
        onOpenAccount: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      const KundliInputScreen(),
      const AIAstrologerDirectoryScreen(),
      const PanchangScreen(),
      const ConsultScreen(),
    ];

    return Scaffold(
      key: _scaffoldKey,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'myastro-shell-ai',
        onPressed: () => setState(() => _selectedIndex = 2),
        child: const Icon(Icons.auto_awesome_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: Icon(Icons.pie_chart_rounded),
              label: 'Kundli'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded),
              label: 'AI'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Panchang'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Talk'),
        ],
      ),
      endDrawer: const ProfileDrawer(),
    );
  }
}