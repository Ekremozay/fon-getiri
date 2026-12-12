import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/fund_explorer/fund_explorer_screen.dart';
import 'screens/ai_reports/ai_reports_screen.dart';
import 'screens/market/market_screen.dart';
import 'screens/my_wallet/my_wallet_screen.dart';

class FonGetiriApp extends StatelessWidget {
  const FonGetiriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fon Getiri AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0A7C5A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A7C5A),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF0A7C5A),
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF0A7C5A),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const FundExplorerScreen(),
    const MarketScreen(),
    const AiReportsScreen(),
    const MyWalletScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Kesfet'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Piyasa'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'AI Rapor'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Cuzdan'),
        ],
      ),
    );
  }
}
