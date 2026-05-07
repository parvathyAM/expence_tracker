import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/firestore_expense_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/savings_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/reminder_screen.dart';
import 'screens/category_breakdown_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/email_verification_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => FirestoreExpenseProvider()..loadExpenses(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReminderProvider()..loadReminders(),
        ),
        ChangeNotifierProvider(create: (_) => SavingsProvider()..loadSavings()),
      ],
      child: MaterialApp(
        title: 'Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.purple,
          scaffoldBackgroundColor: const Color(0xFF1C1C1E),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF1C1C1E),
            selectedItemColor: Color(0xFFB2DFDB), // Pastel Teal
            unselectedItemColor: Colors.grey,
            elevation: 0,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/auth': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/home': (context) => const HomeScreen(),
          '/statistics': (context) => const StatisticsScreen(),
          '/reminders': (context) => const ReminderScreen(),
          '/category_breakdown': (context) => const CategoryBreakdownScreen(),
          '/savings': (context) => const SavingsScreen(),
        },
        onGenerateRoute: (settings) {
          // Custom transition for splash to auth screen
          if (settings.name == '/auth' && settings.arguments == 'fromSplash') {
            return PageRouteBuilder(
              settings: settings,
              pageBuilder:
                  (context, animation, secondaryAnimation) =>
                      const AuthWrapper(),
              transitionDuration: const Duration(milliseconds: 600),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOut),
                    ),
                    child: child,
                  ),
                );
              },
            );
          }
          return null;
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    OverviewScreen(),
    StatisticsScreen(),
    CategoryBreakdownScreen(),
    ReminderScreen(),
  ];

  void _onFabPressed() {
    if (_currentIndex == 3) {
      // Reminder Tab
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder:
            (context) => const Padding(
              padding: EdgeInsets.only(top: 60),
              child: AddReminderSheet(),
            ),
      );
    } else {
      // All other tabs default to Add Transaction
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder:
            (context) => const Padding(
              padding: EdgeInsets.only(top: 60),
              child: AddTransactionSheet(),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_add_transaction',
        onPressed: _onFabPressed,
        backgroundColor: const Color(0xFFB2DFDB),
        child: Icon(
          _currentIndex == 3 ? Icons.add_alert : Icons.add,
          color: Colors.black,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: const Color(0xFF1C1C1E),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                0,
                Icons.dashboard_outlined,
                Icons.dashboard_rounded,
                'Overview',
              ),
              _buildNavItem(
                1,
                Icons.donut_small_outlined,
                Icons.donut_small_rounded,
                'Stats',
              ),
              const SizedBox(width: 48), // Space for FAB
              _buildNavItem(
                2,
                Icons.pie_chart_outline,
                Icons.pie_chart,
                'Breakdown',
              ),
              _buildNavItem(
                3,
                Icons.notifications_outlined,
                Icons.notifications_active,
                'Reminders',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? const Color(0xFFB2DFDB) : Colors.grey,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? const Color(0xFFB2DFDB) : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoggedIn) {
          if (!authProvider.isEmailVerified) {
            return const EmailVerificationScreen();
          }
          // Reload expenses when user is authenticated
          Future.microtask(() {
            context.read<FirestoreExpenseProvider>().loadExpenses();
          });
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
