import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const VilleCabsApp());
}

class VilleCabsApp extends StatelessWidget {
  const VilleCabsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VilleCabs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE8B400), primary: const Color(0xFF1A1A2E)),
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/':               (ctx) => const SplashScreen(),
        '/role-select':    (ctx) => const RoleSelectScreen(),
        '/customer-signup':(ctx) => const CustomerSignupScreen(),
        '/customer-dash':  (ctx) => const CustomerDashboard(),
        '/book-ride':      (ctx) => const BookRideWrapper(),
        '/driver-signup':  (ctx) => const DriverSignupWrapper(),
        '/driver-pending': (ctx) => const DriverPendingScreen(),
        '/driver-dash':    (ctx) => const DriverDashboard(),
        '/admin':          (ctx) => const AdminDashboard(),
      },
    );
  }
}

// ── Placeholder screens (implement each in its own file) ────────────────────
class SplashScreen        extends StatelessWidget { const SplashScreen({super.key});        @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('VilleCabs'))); }
class RoleSelectScreen    extends StatelessWidget { const RoleSelectScreen({super.key});    @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Role Select'))); }
class CustomerSignupScreen extends StatelessWidget { const CustomerSignupScreen({super.key}); @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Customer Signup'))); }
class CustomerDashboard   extends StatelessWidget { const CustomerDashboard({super.key});   @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Customer Dashboard'))); }
class BookRideWrapper     extends StatelessWidget { const BookRideWrapper({super.key});     @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Book Ride'))); }
class DriverSignupWrapper extends StatelessWidget { const DriverSignupWrapper({super.key}); @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Driver Signup'))); }
class DriverPendingScreen extends StatelessWidget { const DriverPendingScreen({super.key}); @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Pending Approval'))); }
class DriverDashboard     extends StatelessWidget { const DriverDashboard({super.key});     @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Driver Dashboard'))); }
class AdminDashboard      extends StatelessWidget { const AdminDashboard({super.key});      @override Widget build(BuildContext ctx) => const Scaffold(body: Center(child: Text('Admin Dashboard'))); }
