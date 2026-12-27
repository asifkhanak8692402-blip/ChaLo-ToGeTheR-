import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

bool firebaseReady = false;
String? startupError;
bool guestSignedIn = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
    try {
      await FirebaseAuth.instance.signInAnonymously();
      guestSignedIn = FirebaseAuth.instance.currentUser != null;
    } catch (e) {
      startupError = 'Guest sign-in unavailable. Check Firebase Anonymous Authentication and internet connection.';
    }
  } catch (e) {
    startupError = 'Firebase could not start. Check the Android Firebase configuration and internet connection.';
  }
  runApp(const ChaloApp());
}

class ChaloApp extends StatelessWidget {
  const ChaloApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ChaLo ToGeTheR', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF087E70), useMaterial3: true),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}
class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Column(children: [
      if (startupError != null)
        MaterialBanner(
          content: Text(startupError!),
          leading: const Icon(Icons.cloud_off),
          actions: [TextButton(onPressed: () {}, child: const Text('OK'))],
        ),
      Expanded(child: [const Home(), const Offer(), const Find(), const Profile()][tab]),
    ])),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.add_road), label: 'Offer'),
      NavigationDestination(icon: Icon(Icons.search), label: 'Find'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
    ]),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: const [
    SizedBox(height: 18), Text('ChaLo ToGeTheR', style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold)),
    Text('Same direction. Shared journey. No payment.'),
    SizedBox(height: 28),
    Card(child: Padding(padding: EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Your next ride starts here', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 8), Text('Offer your empty pillion seat or find a rider going your way. Always free.'),
    ]))),
    ListTile(leading: Icon(Icons.volunteer_activism), title: Text('Always free'), subtitle: Text('No fare, payments or commission.')),
    ListTile(leading: Icon(Icons.route), title: Text('Travel together'), subtitle: Text('Find people heading in the same direction.')),
    ListTile(leading: Icon(Icons.shield_outlined), title: Text('Ride responsibly'), subtitle: Text('Meet publicly and verify each other before travelling.')),
  ]);
}

class Offer extends StatefulWidget {
  const Offer({super.key});
  @override
  State<Offer> createState() => _OfferState();
}
class _OfferState extends State<Offer> {
  final from = TextEditingController(), to = TextEditingController(), time = TextEditingController();
  bool busy = false;
  @override
  void dispose() { from.dispose(); to.dispose(); time.dispose(); super.dispose(); }
  Future<void> post() async {
    if (!firebaseReady || !guestSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guest sign-in is unavailable. Check internet and enable Anonymous sign-in in Firebase.')));
      return;
    }
    if ([from, to, time].any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all fields first.'))); return;
    }
    setState(() => busy = true);
    try {
      await FirebaseFirestore.instance.collection('rides').add({
        'riderUid': FirebaseAuth.instance.currentUser!.uid,
        'originText': from.text.trim(), 'destinationText': to.text.trim(),
        'departureText': time.text.trim(), 'availableSeats': 1,
        'status': 'open', 'isFree': true, 'createdAt': FieldValue.serverTimestamp(),
      });
      from.clear(); to.clear(); time.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Free ride posted!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Post failed: $e')));
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Offer a ride', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    const Text('Share your empty pillion seat for free.'),
    const SizedBox(height: 20),
    TextField(controller: from, decoration: const InputDecoration(labelText: 'Starting point', border: OutlineInputBorder(), prefixIcon: Icon(Icons.trip_origin))),
    const SizedBox(height: 14),
    TextField(controller: to, decoration: const InputDecoration(labelText: 'Going to', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on_outlined))),
    const SizedBox(height: 14),
    TextField(controller: time, decoration: const InputDecoration(labelText: 'Departure date / time', hintText: 'e.g. Tomorrow 8 AM', border: OutlineInputBorder(), prefixIcon: Icon(Icons.schedule))),
    const SizedBox(height: 18),
    FilledButton(onPressed: busy ? null : post, child: Text(busy ? 'Posting…' : 'Post free ride')),
    const SizedBox(height: 8), const Text('One pillion seat only. No money may be requested.', style: TextStyle(color: Colors.grey)),
  ]);
}

class Find extends StatelessWidget {
  const Find({super.key});
  @override
  Widget build(BuildContext context) {
    if (!firebaseReady || !guestSignedIn) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Ride search needs an internet connection and Firebase Guest sign-in. You can still explore the app.'),
      ));
    }
    return Column(children: [
    const Padding(padding: EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text('Find a ride', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)))),
    Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('rides').where('status', isEqualTo: 'open').limit(50).snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return const Center(child: Text('Could not load rides. Check Firebase setup and Firestore rules.'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final rides = snap.data!.docs.where((d) => d.data()['riderUid'] != FirebaseAuth.instance.currentUser?.uid).toList();
        if (rides.isEmpty) return const Center(child: Text('No open rides yet. Check again soon.'));
        return ListView.builder(itemCount: rides.length, itemBuilder: (context, i) {
          final d = rides[i], data = d.data();
          return Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.two_wheeler)),
            title: Text('${data['originText']} → ${data['destinationText']}'),
            subtitle: Text('${data['departureText']} • Free • 1 seat'),
            trailing: IconButton(icon: const Icon(Icons.send), onPressed: () async {
              try {
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await d.reference.collection('requests').doc(uid).set({'passengerUid': uid, 'status': 'pending', 'createdAt': FieldValue.serverTimestamp()});
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request sent. Confirm details safely with the rider.')));
              } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request could not be sent.'))); }
            }),
          ));
        });
      },
    )),
  ]);
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    SizedBox(height: 18), CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36)),
    SizedBox(height: 12), Center(child: Text('Guest account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
    Center(child: Text('No phone number or OTP required')),
    SizedBox(height: 20),
    ListTile(leading: Icon(Icons.lock_outline), title: Text('Private guest ID'), subtitle: Text('Firebase creates an anonymous account automatically.')),
    ListTile(leading: Icon(Icons.report_gmailerrorred_outlined), title: Text('Safety features not ready'), subtitle: Text('Identity checks, SOS, live trip sharing and report/block are not implemented yet. This is not a safety guarantee.')),
  ]);
}
