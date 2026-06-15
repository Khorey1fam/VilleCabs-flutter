import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey:            'AIzaSyBVqEGP2thMlrwv381IJWjDasgfbY0qUi8',
      authDomain:        'villecabs.firebaseapp.com',
      projectId:         'villecabs',
      storageBucket:     'villecabs.firebasestorage.app',
      messagingSenderId: '889842675525',
      appId:             '1:889842675525:web:793b190fa0c06e0bb2d82c',
    ),
  );
  runApp(const VilleCabsApp());
}

// ── Theme ─────────────────────────────────────────────────────────────────────
const kYellow  = Color(0xFFE8B400);
const kDark    = Color(0xFF1A1A2E);
const kGreen   = Color(0xFF1A9E5A);
const kBg      = Color(0xFF0F1923);
const kCard    = Color(0xFF1A1F2E);
const kText    = Colors.white;
const kSubtext = Color(0x99FFFFFF);

// ── App ───────────────────────────────────────────────────────────────────────
class VilleCabsApp extends StatelessWidget {
  const VilleCabsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VilleCabs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.dark(primary: kYellow),
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

// ── Auth Gate ─────────────────────────────────────────────────────────────────
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: kYellow)));
        }
        if (snapshot.hasData) return const RoleRouter();
        return const SplashScreen();
      },
    );
  }
}

// ── Role Router ───────────────────────────────────────────────────────────────
class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  String? role;

  @override
  void initState() {
    super.initState();
    _getRole();
  }

  Future<void> _getRole() async {
    final uid  = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final cSnap = await FirebaseFirestore.instance.collection('customers').doc(uid).get();
    if (cSnap.exists) { setState(() => role = 'customer'); return; }
    final dSnap = await FirebaseFirestore.instance.collection('drivers').doc(uid).get();
    if (dSnap.exists) setState(() => role = 'driver');
  }

  @override
  Widget build(BuildContext context) {
    if (role == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: kYellow)));
    if (role == 'driver') return const DriverDash();
    return const CustomerDash();
  }
}

// ── SPLASH ────────────────────────────────────────────────────────────────────
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: kYellow, shape: BoxShape.circle),
              child: const Center(child: Text('🚕', style: TextStyle(fontSize: 40))),
            ),
            const SizedBox(height: 16),
            const Text('VilleCabs', style: TextStyle(color: kText, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 3)),
            const SizedBox(height: 6),
            const Text("Manchester, Jamaica's ride service", style: TextStyle(color: kSubtext, fontSize: 14)),
            const SizedBox(height: 48),
            _YellowBtn(label: 'Get Started', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoleSelect()))),
            const SizedBox(height: 12),
            _OutlineBtn(label: 'Driver Login', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverLogin()))),
          ],
        ),
      ),
    );
  }
}

// ── ROLE SELECT ───────────────────────────────────────────────────────────────
class RoleSelect extends StatelessWidget {
  const RoleSelect({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Join VilleCabs'), foregroundColor: kText),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoleCard(icon: '👤', title: 'Book a Ride', sub: 'Request rides around Manchester',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerSignup()))),
            const SizedBox(height: 16),
            _RoleCard(icon: '🚗', title: 'Become a Driver', sub: 'Earn money driving in Manchester',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverSignup()))),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String icon, title, sub;
  final VoidCallback onTap;
  const _RoleCard({required this.icon, required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500)),
            Text(sub,   style: const TextStyle(color: kSubtext, fontSize: 13)),
          ])),
          const Icon(Icons.chevron_right, color: kSubtext),
        ]),
      ),
    );
  }
}

// ── CUSTOMER SIGNUP ───────────────────────────────────────────────────────────
class CustomerSignup extends StatefulWidget {
  const CustomerSignup({super.key});

  @override
  State<CustomerSignup> createState() => _CustomerSignupState();
}

class _CustomerSignupState extends State<CustomerSignup> {
  final _name  = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _signup() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);
      await FirebaseFirestore.instance.collection('customers').doc(cred.user!.uid).set({
        'name': _name.text.trim(), 'phone': _phone.text.trim(),
        'email': _email.text.trim(), 'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await cred.user!.sendEmailVerification();
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerDash()));
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Create Account'), foregroundColor: kText),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          if (_error.isNotEmpty) _ErrorBox(msg: _error),
          _Field(label: 'Full Name',    ctrl: _name,  hint: 'Kezia Brown'),
          _Field(label: 'Phone',        ctrl: _phone, hint: '+1 (876) 555-0100'),
          _Field(label: 'Email',        ctrl: _email, hint: 'you@email.com',    type: TextInputType.emailAddress),
          _Field(label: 'Password',     ctrl: _pass,  hint: 'Min 6 characters', obscure: true),
          const SizedBox(height: 8),
          _YellowBtn(label: _loading ? 'Creating account...' : 'Create Account', onTap: _loading ? null : _signup),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerLogin())),
            child: const Text('Already have an account? Log in', style: TextStyle(color: kYellow, fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}

// ── CUSTOMER LOGIN ────────────────────────────────────────────────────────────
class CustomerLogin extends StatefulWidget {
  const CustomerLogin({super.key});

  @override
  State<CustomerLogin> createState() => _CustomerLoginState();
}

class _CustomerLoginState extends State<CustomerLogin> {
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _login() async {
    setState(() { _loading = true; _error = ''; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerDash()));
    } catch (e) {
      setState(() => _error = 'Incorrect email or password.');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Log In'), foregroundColor: kText),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          if (_error.isNotEmpty) _ErrorBox(msg: _error),
          _Field(label: 'Email',    ctrl: _email, hint: 'you@email.com', type: TextInputType.emailAddress),
          _Field(label: 'Password', ctrl: _pass,  hint: 'Your password', obscure: true),
          const SizedBox(height: 8),
          _YellowBtn(label: _loading ? 'Logging in...' : 'Log In', onTap: _loading ? null : _login),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerSignup())),
            child: const Text('Create an account', style: TextStyle(color: kYellow, fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}

// ── DRIVER LOGIN ──────────────────────────────────────────────────────────────
class DriverLogin extends StatefulWidget {
  const DriverLogin({super.key});

  @override
  State<DriverLogin> createState() => _DriverLoginState();
}

class _DriverLoginState extends State<DriverLogin> {
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _login() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);
      final snap = await FirebaseFirestore.instance.collection('drivers').doc(cred.user!.uid).get();
      if (!snap.exists) { setState(() => _error = 'No driver account found.'); setState(() => _loading = false); return; }
      final status = snap.data()?['status'];
      if (status == 'pending')  { setState(() => _error = 'Your application is pending admin approval.'); setState(() => _loading = false); return; }
      if (status == 'rejected') { setState(() => _error = 'Your application was not approved.'); setState(() => _loading = false); return; }
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DriverDash()));
    } catch (e) {
      setState(() => _error = 'Incorrect email or password.');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Driver Login'), foregroundColor: kText),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          if (_error.isNotEmpty) _ErrorBox(msg: _error),
          _Field(label: 'Email',    ctrl: _email, hint: 'you@email.com', type: TextInputType.emailAddress),
          _Field(label: 'Password', ctrl: _pass,  hint: 'Your password', obscure: true),
          const SizedBox(height: 8),
          _YellowBtn(label: _loading ? 'Logging in...' : 'Login', onTap: _loading ? null : _login),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DriverSignup())),
            child: const Text('New driver? Apply here', style: TextStyle(color: kYellow, fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}

// ── DRIVER SIGNUP ─────────────────────────────────────────────────────────────
class DriverSignup extends StatefulWidget {
  const DriverSignup({super.key});

  @override
  State<DriverSignup> createState() => _DriverSignupState();
}

class _DriverSignupState extends State<DriverSignup> {
  final _name  = TextEditingController();
  final _trn   = TextEditingController();
  final _dob   = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  final _make  = TextEditingController();
  final _model = TextEditingController();
  final _plate = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _submit() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(), password: _pass.text);
      await FirebaseFirestore.instance.collection('drivers').doc(cred.user!.uid).set({
        'name': _name.text.trim(), 'trn': _trn.text.trim(), 'dob': _dob.text.trim(),
        'phone': _phone.text.trim(), 'email': _email.text.trim(),
        'vehicleMake': _make.text.trim(), 'vehicleModel': _model.text.trim(),
        'licensePlate': _plate.text.trim(), 'status': 'pending', 'role': 'driver',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DriverPending()));
    } catch (e) {
      setState(() => _error = e.toString());
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Driver Registration'), foregroundColor: kText),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          if (_error.isNotEmpty) _ErrorBox(msg: _error),
          _Field(label: 'Full Legal Name', ctrl: _name,  hint: 'As on your ID'),
          _Field(label: 'TRN',             ctrl: _trn,   hint: '000-000-000'),
          _Field(label: 'Date of Birth',   ctrl: _dob,   hint: 'DD/MM/YYYY'),
          _Field(label: 'Phone Number',    ctrl: _phone, hint: '+1 (876) 555-0100'),
          _Field(label: 'Email',           ctrl: _email, hint: 'you@email.com', type: TextInputType.emailAddress),
          _Field(label: 'Password',        ctrl: _pass,  hint: 'Min 6 characters', obscure: true),
          const Divider(color: Colors.white12, height: 32),
          _Field(label: 'Vehicle Make',    ctrl: _make,  hint: 'e.g. Toyota'),
          _Field(label: 'Vehicle Model',   ctrl: _model, hint: 'e.g. Corolla'),
          _Field(label: 'License Plate',   ctrl: _plate, hint: 'e.g. PP1234'),
          const SizedBox(height: 8),
          _YellowBtn(label: _loading ? 'Submitting...' : 'Submit Application', onTap: _loading ? null : _submit),
        ]),
      ),
    );
  }
}

// ── DRIVER PENDING ────────────────────────────────────────────────────────────
class DriverPending extends StatelessWidget {
  const DriverPending({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('⏳', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('Pending Admin Approval', style: TextStyle(color: kText, fontSize: 20, fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            const Text('Our team will review your application within 24–48 hours.', style: TextStyle(color: kSubtext, fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            _OutlineBtn(label: 'Back to Home', onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()))),
          ]),
        ),
      ),
    );
  }
}

// ── CUSTOMER DASHBOARD ────────────────────────────────────────────────────────
class CustomerDash extends StatefulWidget {
  const CustomerDash({super.key});

  @override
  State<CustomerDash> createState() => _CustomerDashState();
}

class _CustomerDashState extends State<CustomerDash> {
  int _tab = 0;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    FirebaseFirestore.instance.collection('bookings')
      .where('customerId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .snapshots().listen((snap) {
        final rides = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        rides.sort((a, b) => ((b['createdAt'] as Timestamp?)?.seconds ?? 0).compareTo((a['createdAt'] as Timestamp?)?.seconds ?? 0));
        if (mounted) setState(() => _history = rides);
      });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final totalSpent = _history.fold<int>(0, (s, r) => s + ((r['fare'] as num?)?.toInt() ?? 0));

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kDark,
        title: Text('Good day, ${user?.displayName?.split(' ').first ?? 'Rider'} 👋', style: const TextStyle(color: kText, fontSize: 16)),
        actions: [IconButton(icon: const Icon(Icons.logout, color: kSubtext), onPressed: _logout)],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          // Book tab
          Center(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('🚕', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text('Book a Ride', style: TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Manchester, Jamaica', style: TextStyle(color: kSubtext, fontSize: 14)),
              const SizedBox(height: 32),
              _YellowBtn(label: 'Book a Ride', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookRide()))),
            ]),
          )),
          // History tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                Expanded(child: _StatCard(label: 'Total rides', value: '${_history.length}', color: kYellow)),
                const SizedBox(width: 10),
                Expanded(child: _StatCard(label: 'Total spent', value: 'J\$${totalSpent.toString()}', color: kGreen)),
              ]),
              const SizedBox(height: 16),
              if (_history.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No rides yet', style: TextStyle(color: kSubtext)))),
              ..._history.map((r) => _RideHistoryCard(ride: r)),
            ],
          ),
          // Profile tab
          const CustomerProfile(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        backgroundColor: kDark,
        selectedItemColor: kYellow,
        unselectedItemColor: kSubtext,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Book'),
          BottomNavigationBarItem(icon: Icon(Icons.history),        label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person),         label: 'Profile'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
      child: Column(children: [
        Text(label, style: const TextStyle(color: kSubtext, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _RideHistoryCard extends StatelessWidget {
  final Map<String, dynamic> ride;
  const _RideHistoryCard({required this.ride});

  @override
  Widget build(BuildContext context) {
    final ts   = ride['completedAt'] as Timestamp?;
    final date = ts != null ? DateTime.fromMillisecondsSinceEpoch(ts.millisecondsSinceEpoch).toString().substring(0, 10) : '--';
    final from = ((ride['pickup']?['address'] ?? '--') as String).split(',').first;
    final to   = ((ride['dropoff']?['address'] ?? '--') as String).split(',').first;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(date, style: const TextStyle(color: kText, fontSize: 13, fontWeight: FontWeight.w500)),
          Text('J\$${ride['fare'] ?? '--'}', style: const TextStyle(color: kGreen, fontSize: 15, fontWeight: FontWeight.w500)),
        ]),
        const SizedBox(height: 8),
        Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: kGreen, shape: BoxShape.circle)), const SizedBox(width: 8), Text(from, style: const TextStyle(color: kSubtext, fontSize: 12))]),
        const SizedBox(height: 4),
        Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: kYellow, shape: BoxShape.circle)), const SizedBox(width: 8), Text(to,   style: const TextStyle(color: kSubtext, fontSize: 12))]),
        const SizedBox(height: 8),
        Text('Driver: ${ride['driverName'] ?? '--'}', style: const TextStyle(color: kSubtext, fontSize: 11)),
      ]),
    );
  }
}

// ── CUSTOMER PROFILE ──────────────────────────────────────────────────────────
class CustomerProfile extends StatelessWidget {
  const CustomerProfile({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: Column(children: [
        CircleAvatar(radius: 36, backgroundColor: kYellow.withOpacity(0.2), child: const Text('👤', style: TextStyle(fontSize: 34))),
        const SizedBox(height: 10),
        Text(user?.displayName ?? user?.email ?? 'Rider', style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500)),
        Text(user?.email ?? '', style: const TextStyle(color: kSubtext, fontSize: 12)),
      ])),
      const SizedBox(height: 24),
      _OutlineBtn(label: 'Logout', onTap: () => _logout(context)),
    ]);
  }
}

// ── BOOK RIDE ─────────────────────────────────────────────────────────────────
class BookRide extends StatefulWidget {
  const BookRide({super.key});

  @override
  State<BookRide> createState() => _BookRideState();
}

class _BookRideState extends State<BookRide> {
  final _pickup  = TextEditingController();
  final _dropoff = TextEditingController();
  String _vehicle = 'VilleRide';
  bool _loading = false;

  final _vehicles = ['VilleRide', 'VilleXL', 'VilleMoto'];
  final _fares    = {'VilleRide': 300, 'VilleXL': 400, 'VilleMoto': 200};

  Future<void> _book() async {
    if (_pickup.text.isEmpty || _dropoff.text.isEmpty) return;
    setState(() => _loading = true);
    final uid  = FirebaseAuth.instance.currentUser?.uid;
    final snap = await FirebaseFirestore.instance.collection('customers').doc(uid).get();
    final name = snap.data()?['name'] ?? 'Customer';
    await FirebaseFirestore.instance.collection('bookings').add({
      'customerId':   uid,
      'customerName': name,
      'pickup':       {'address': _pickup.text.trim(),  'lat': 18.0416, 'lng': -77.5036},
      'dropoff':      {'address': _dropoff.text.trim(), 'lat': 18.02,   'lng': -77.48},
      'vehicleType':  _vehicle,
      'fare':         _fares[_vehicle],
      'distanceKm':   5.0,
      'status':       'searching',
      'paymentMethod':'cash',
      'createdAt':    FieldValue.serverTimestamp(),
    });
    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Booking created! Finding your driver...'), backgroundColor: kGreen));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kDark, title: const Text('Book a Ride'), foregroundColor: kText),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          _Field(label: 'Pickup Location',  ctrl: _pickup,  hint: 'e.g. 16 Villa Road, Mandeville'),
          _Field(label: 'Drop-off Location', ctrl: _dropoff, hint: 'e.g. Christiana, Manchester'),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: Text('Vehicle type', style: TextStyle(color: kSubtext, fontSize: 11))),
          const SizedBox(height: 8),
          Row(children: _vehicles.map((v) => Expanded(child: GestureDetector(
            onTap: () => setState(() => _vehicle = v),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _vehicle == v ? kYellow.withOpacity(0.15) : kCard,
                border: Border.all(color: _vehicle == v ? kYellow : Colors.white12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                Text(v == 'VilleRide' ? '🚗' : v == 'VilleXL' ? '🚙' : '🏍️', style: const TextStyle(fontSize: 22)),
                Text(v, style: TextStyle(color: _vehicle == v ? kYellow : kText, fontSize: 10)),
                Text('J\$${_fares[v]}', style: const TextStyle(color: kSubtext, fontSize: 10)),
              ]),
            ),
          ))).toList()),
          const Spacer(),
          _YellowBtn(label: _loading ? 'Booking...' : 'Book Ride — J\$${_fares[_vehicle]}', onTap: _loading ? null : _book),
        ]),
      ),
    );
  }
}

// ── DRIVER DASHBOARD ──────────────────────────────────────────────────────────
class DriverDash extends StatefulWidget {
  const DriverDash({super.key});

  @override
  State<DriverDash> createState() => _DriverDashState();
}

class _DriverDashState extends State<DriverDash> {
  int _tab = 0;
  List<Map<String, dynamic>> _rides    = [];
  List<Map<String, dynamic>> _earnings = [];

  @override
  void initState() {
    super.initState();
    _listenRides();
    _listenEarnings();
  }

  void _listenRides() {
    FirebaseFirestore.instance.collection('bookings')
      .where('status', isEqualTo: 'searching')
      .snapshots().listen((snap) {
        if (mounted) setState(() => _rides = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
      });
  }

  void _listenEarnings() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    FirebaseFirestore.instance.collection('bookings')
      .where('driverId', isEqualTo: uid)
      .where('status', isEqualTo: 'completed')
      .snapshots().listen((snap) {
        if (mounted) setState(() => _earnings = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
      });
  }

  Future<void> _accept(String rideId) async {
    final uid  = FirebaseAuth.instance.currentUser?.uid;
    final snap = await FirebaseFirestore.instance.collection('drivers').doc(uid).get();
    final d    = snap.data() ?? {};
    await FirebaseFirestore.instance.collection('bookings').doc(rideId).update({
      'driverId':     uid,
      'driverName':   d['name'] ?? 'Driver',
      'vehicleMake':  d['vehicleMake']  ?? '',
      'vehicleModel': d['vehicleModel'] ?? '',
      'licensePlate': d['licensePlate'] ?? '',
      'status':       'active',
      'acceptedAt':   FieldValue.serverTimestamp(),
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Ride accepted!'), backgroundColor: kGreen));
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
  }

  int get _totalEarnings => _earnings.fold(0, (s, r) => s + (((r['fare'] as num?) ?? 0) * 0.85).toInt());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kDark,
        title: const Text('Driver Dashboard', style: TextStyle(color: kText)),
        actions: [IconButton(icon: const Icon(Icons.logout, color: kSubtext), onPressed: _logout)],
      ),
      body: IndexedStack(index: _tab, children: [
        // Rides tab
        _rides.isEmpty
          ? const Center(child: Text('No ride requests right now', style: TextStyle(color: kSubtext)))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _rides.length,
              itemBuilder: (_, i) {
                final r = _rides[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(r['customerName'] ?? '--', style: const TextStyle(color: kText, fontSize: 14, fontWeight: FontWeight.w500)),
                      Text('J\$${r['fare'] ?? '--'}', style: const TextStyle(color: kGreen, fontSize: 15, fontWeight: FontWeight.w500)),
                    ]),
                    const SizedBox(height: 6),
                    Text('📍 ${(r['pickup']?['address'] ?? '--').toString().split(',').first}', style: const TextStyle(color: kSubtext, fontSize: 12)),
                    Text('🏁 ${(r['dropoff']?['address'] ?? '--').toString().split(',').first}', style: const TextStyle(color: kSubtext, fontSize: 12)),
                    const SizedBox(height: 10),
                    SizedBox(width: double.infinity, child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: kText),
                      onPressed: () => _accept(r['id']),
                      child: const Text('✓ Accept'),
                    )),
                  ]),
                );
              },
            ),
        // Earnings tab
        ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Expanded(child: _StatCard(label: 'Total rides', value: '${_earnings.length}', color: kYellow)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(label: 'Total earned', value: 'J\$$_totalEarnings', color: kGreen)),
          ]),
          const SizedBox(height: 16),
          const Text('Recent rides', style: TextStyle(color: kSubtext, fontSize: 12)),
          const SizedBox(height: 8),
          ..._earnings.map((r) => _RideHistoryCard(ride: r)),
        ]),
        // Profile tab
        const DriverProfile(),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        backgroundColor: kDark,
        selectedItemColor: kYellow,
        unselectedItemColor: kSubtext,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Rides'),
          BottomNavigationBarItem(icon: Icon(Icons.attach_money),   label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person),         label: 'Profile'),
        ],
      ),
    );
  }
}

// ── DRIVER PROFILE ────────────────────────────────────────────────────────────
class DriverProfile extends StatelessWidget {
  const DriverProfile({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: Column(children: [
        CircleAvatar(radius: 36, backgroundColor: kYellow.withOpacity(0.2), child: const Text('🚗', style: TextStyle(fontSize: 34))),
        const SizedBox(height: 10),
        Text(user?.email ?? 'Driver', style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w500)),
      ])),
      const SizedBox(height: 32),
      _OutlineBtn(label: 'Logout', onTap: () => _logout(context)),
    ]);
  }
}

// ── SHARED WIDGETS ────────────────────────────────────────────────────────────
class _YellowBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _YellowBtn({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: kYellow, foregroundColor: kDark, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _OutlineBtn({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: kText, side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label, hint;
  final TextEditingController ctrl;
  final bool obscure;
  final TextInputType type;
  const _Field({required this.label, required this.ctrl, required this.hint, this.obscure = false, this.type = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: kSubtext, fontSize: 11)),
      const SizedBox(height: 4),
      TextField(
        controller: ctrl, obscureText: obscure, keyboardType: type,
        style: const TextStyle(color: kText, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: Color(0x55FFFFFF)),
          filled: true, fillColor: const Color(0x14FFFFFF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      const SizedBox(height: 14),
    ]);
  }
}

class _ErrorBox extends StatelessWidget {
  final String msg;
  const _ErrorBox({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.4))),
      child: Text('⚠️ $msg', style: const TextStyle(color: Color(0xFFf09595), fontSize: 13)),
    );
  }
}
