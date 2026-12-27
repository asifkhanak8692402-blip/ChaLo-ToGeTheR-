import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

bool firebaseReady = false;
bool guestSignedIn = false;
String? startupError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
    await FirebaseAuth.instance.signInAnonymously();
    guestSignedIn = FirebaseAuth.instance.currentUser != null;
  } catch (_) {
    startupError = 'Internet/Firebase error. Enable Anonymous sign-in in Firebase.';
  }
  runApp(const ChaloApp());
}
bool get signedIn => firebaseReady && guestSignedIn && FirebaseAuth.instance.currentUser != null;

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
  static const pages = [Home(), Offer(), Find(), MyRides(), Requests(), MyRequests(), Profile()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Column(children: [
      if (startupError != null) MaterialBanner(content: Text(startupError!), leading: const Icon(Icons.cloud_off), actions: [TextButton(onPressed: () {}, child: const Text('OK'))]),
      Expanded(child: pages[tab]),
    ])),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.add_road), label: 'Offer'),
      NavigationDestination(icon: Icon(Icons.search), label: 'Find'),
      NavigationDestination(icon: Icon(Icons.two_wheeler), label: 'My Rides'),
      NavigationDestination(icon: Icon(Icons.inbox_outlined), label: 'Requests'),
      NavigationDestination(icon: Icon(Icons.map_outlined), label: 'My Requests'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
    ]),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: const [
    SizedBox(height: 16), Text('ChaLo ToGeTheR', style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold)),
    Text('Same direction. Shared journey. No payment.'),
    SizedBox(height: 24),
    Card(child: Padding(padding: EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Travel together, for free', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 8), Text('Offer your empty pillion seat or request a ride from someone going your way.'),
    ]))),
    ListTile(leading: Icon(Icons.volunteer_activism), title: Text('Always free'), subtitle: Text('No fare, payments or commission.')),
    ListTile(leading: Icon(Icons.event_seat), title: Text('One pillion seat'), subtitle: Text('Only one passenger can be confirmed.')),
    ListTile(leading: Icon(Icons.shield_outlined), title: Text('Travel responsibly'), subtitle: Text('Meet in public and wear helmets.')),
    Padding(padding: EdgeInsets.all(12), child: Text('Guest accounts do not verify identity. Do not share sensitive information or travel with someone you do not trust.', style: TextStyle(color: Colors.deepOrange))),
  ]);
}

class Offer extends StatefulWidget {
  const Offer({super.key});
  @override
  State<Offer> createState() => _OfferState();
}
class _OfferState extends State<Offer> {
  final from = TextEditingController(), to = TextEditingController(), when = TextEditingController();
  bool busy = false;
  @override
  void dispose() { from.dispose(); to.dispose(); when.dispose(); super.dispose(); }
  Future<void> post() async {
    if (!signedIn) return msg('Guest sign-in unavailable. Check Firebase setup.');
    if ([from, to, when].any((c) => c.text.trim().isEmpty)) return msg('Fill all fields first.');
    setState(() => busy = true);
    try {
      await FirebaseFirestore.instance.collection('rides').add({
        'riderUid': FirebaseAuth.instance.currentUser!.uid,
        'originText': from.text.trim(), 'destinationText': to.text.trim(),
        'departureText': when.text.trim(), 'availableSeats': 1,
        'status': 'open', 'isFree': true, 'createdAt': FieldValue.serverTimestamp(),
      });
      from.clear(); to.clear(); when.clear(); msg('Free ride posted.');
    } catch (_) { msg('Could not post. Check Firestore rules.'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  void msg(String s) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s))); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Offer a ride', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    const Text('Share your empty pillion seat for free.'), const SizedBox(height: 20),
    TextField(controller: from, decoration: const InputDecoration(labelText: 'Starting point', border: OutlineInputBorder())),
    const SizedBox(height: 14), TextField(controller: to, decoration: const InputDecoration(labelText: 'Going to', border: OutlineInputBorder())),
    const SizedBox(height: 14), TextField(controller: when, decoration: const InputDecoration(labelText: 'Departure date / time', hintText: 'e.g. 28 Dec, 8 AM', border: OutlineInputBorder())),
    const SizedBox(height: 18), FilledButton(onPressed: busy ? null : post, child: Text(busy ? 'Posting…' : 'Post free ride')),
    const Text('One seat only. Never ask for or offer money.'),
  ]);
}

class Find extends StatelessWidget {
  const Find({super.key});
  @override
  Widget build(BuildContext context) {
    if (!signedIn) return const Center(child: Text('Connect to internet to find rides.'));
    return Column(children: [
      const Padding(padding: EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text('Find a ride', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)))),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('rides').where('status', isEqualTo: 'open').limit(50).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Could not load rides. Check Firestore rules.'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final uid = FirebaseAuth.instance.currentUser!.uid;
          final rides = snap.data!.docs.where((d) => d.data()['riderUid'] != uid).toList();
          if (rides.isEmpty) return const Center(child: Text('No open rides yet.'));
          return ListView(children: rides.map((d) {
            final x = d.data();
            return Card(child: ListTile(
              leading: const Icon(Icons.two_wheeler),
              title: Text(x['originText'].toString() + ' → ' + x['destinationText'].toString()),
              subtitle: Text(x['departureText'].toString() + ' • Free • 1 seat'),
              trailing: IconButton(icon: const Icon(Icons.send), onPressed: () async {
                try {
                  await d.reference.collection('requests').doc(uid).set({'passengerUid': uid, 'status': 'pending', 'createdAt': FieldValue.serverTimestamp()});
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request sent. Track it in Requests.')));
                } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request failed.'))); }
              }),
            ));
          }).toList());
        },
      )),
    ]);
  }
}

class MyRides extends StatelessWidget {
  const MyRides({super.key});
  @override
  Widget build(BuildContext context) {
    if (!signedIn) return const Center(child: Text('Sign-in required.'));
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Column(children: [
      const Padding(padding: EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text('My rides', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)))),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('rides').where('riderUid', isEqualTo: uid).limit(50).snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Could not load your rides.'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('You have not offered a ride yet.'));
          return ListView(children: snap.data!.docs.map((d) {
            final x = d.data();
            return Card(child: ListTile(leading: const Icon(Icons.two_wheeler),
              title: Text(x['originText'].toString() + ' → ' + x['destinationText'].toString()),
              subtitle: Text(x['departureText'].toString() + ' • ' + x['status'].toString()),
              trailing: x['status'] == 'booked'
                ? IconButton(tooltip: 'Live GPS and SOS', icon: const Icon(Icons.my_location), onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ActiveRide(rideId: d.id)));
                  })
                : null));
          }).toList());
        },
      )),
    ]);
  }
}

class Requests extends StatelessWidget {
  const Requests({super.key});
  Future<void> decide(BuildContext context, DocumentReference<Map<String, dynamic>> rideRef, DocumentReference<Map<String, dynamic>> reqRef, String status) async {
    try {
      if (status == 'accepted') {
        await FirebaseFirestore.instance.runTransaction((tx) async {
          final ride = await tx.get(rideRef);
          final req = await tx.get(reqRef);
          if (ride.data()?['status'] != 'open' || req.data()?['status'] != 'pending') throw Exception('Already taken');
          tx.update(rideRef, {'status': 'booked', 'availableSeats': 0, 'acceptedPassengerUid': req.data()!['passengerUid']});
          tx.update(reqRef, {'status': 'accepted'});
        });
      } else {
        await reqRef.update({'status': 'rejected'});
      }
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request ' + status + '.')));
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update. The seat may already be booked.')));
    }
  }
  @override
  Widget build(BuildContext context) {
    if (!signedIn) return const Center(child: Text('Sign-in required.'));
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Column(children: [
      const Padding(padding: EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text('Requests for your rides', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)))),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('rides').where('riderUid', isEqualTo: uid).limit(50).snapshots(),
        builder: (context, rides) {
          if (rides.hasError) return const Center(child: Text('Could not load rides.'));
          if (!rides.hasData) return const Center(child: CircularProgressIndicator());
          if (rides.data!.docs.isEmpty) return const Center(child: Text('Offer a ride to receive requests.'));
          return ListView(children: rides.data!.docs.map((rideDoc) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: rideDoc.reference.collection('requests').snapshots(),
            builder: (context, reqs) {
              if (!reqs.hasData) return const SizedBox.shrink();
              final ride = rideDoc.data();
              return Column(children: reqs.data!.docs.map((reqDoc) {
                final r = reqDoc.data();
                return Card(child: ListTile(
                  title: Text(ride['originText'].toString() + ' → ' + ride['destinationText'].toString()),
                  subtitle: Text('Passenger request • ' + r['status'].toString()),
                  trailing: r['status'] == 'pending' && ride['status'] == 'open'
                    ? Wrap(children: [
                        IconButton(tooltip: 'Accept', icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => decide(context, rideDoc.reference, reqDoc.reference, 'accepted')),
                        IconButton(tooltip: 'Reject', icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => decide(context, rideDoc.reference, reqDoc.reference, 'rejected')),
                      ]) : null,
                ));
              }).toList());
            },
          )).toList());
        },
      )),
    ]);
  }
}


class ActiveRide extends StatefulWidget {
  final String rideId;
  const ActiveRide({super.key, required this.rideId});
  @override
  State<ActiveRide> createState() => _ActiveRideState();
}
class _ActiveRideState extends State<ActiveRide> {
  StreamSubscription<Position>? _sub;
  bool tracking = false, sendingSos = false;
  String status = 'GPS sharing is off.';
  DocumentReference<Map<String, dynamic>> get ride =>
    FirebaseFirestore.instance.collection('rides').doc(widget.rideId);

  Future<bool> _permission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      setState(() => status = 'Phone location/GPS is off. Turn it on first.');
      return false;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      setState(() => status = 'Location permission not granted.');
      return false;
    }
    return true;
  }
  Future<void> startTracking() async {
    if (!await _permission()) return;
    try {
      final pos = await Geolocator.getCurrentPosition();
      await ride.collection('liveLocation').doc('current').set({
        'latitude': pos.latitude, 'longitude': pos.longitude,
        'accuracy': pos.accuracy, 'updatedAt': FieldValue.serverTimestamp(),
        'sharing': true, 'updatedBy': FirebaseAuth.instance.currentUser!.uid,
      });
      _sub?.cancel();
      _sub = Geolocator.getPositionStream(locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high, distanceFilter: 10,
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'ChaLo ToGeTheR live location',
          notificationText: 'Sharing your ride location with your accepted ride partner.',
          notificationChannelName: 'Ride location sharing',
          enableWakeLock: true, setOngoing: true,
        ),
      )).listen((p) async {
        try {
          await ride.collection('liveLocation').doc('current').set({
            'latitude': p.latitude, 'longitude': p.longitude,
            'accuracy': p.accuracy, 'updatedAt': FieldValue.serverTimestamp(),
            'sharing': true, 'updatedBy': FirebaseAuth.instance.currentUser!.uid,
          });
        } catch (_) {}
      });
      if (mounted) setState(() { tracking = true; status = 'Live GPS sharing while this screen stays active.'; });
    } catch (_) { if (mounted) setState(() => status = 'Could not start GPS sharing.'); }
  }
  Future<void> stopTracking() async {
    await _sub?.cancel(); _sub = null;
    try { await ride.collection('liveLocation').doc('current').set({'sharing': false, 'updatedAt': FieldValue.serverTimestamp(), 'updatedBy': FirebaseAuth.instance.currentUser!.uid}, SetOptions(merge: true)); } catch (_) {}
    if (mounted) setState(() { tracking = false; status = 'GPS sharing stopped.'; });
  }
  Future<void> sendSos() async {
    if (sendingSos) return;
    setState(() => sendingSos = true);
    try {
      if (!await _permission()) return;
      final p = await Geolocator.getCurrentPosition();
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await ride.collection('sos').add({
        'senderUid': uid, 'latitude': p.latitude, 'longitude': p.longitude,
        'createdAt': FieldValue.serverTimestamp(), 'status': 'active',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SOS alert saved for your ride partner. Call 112 if you are in immediate danger.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SOS could not be sent. Try calling 112 directly.')));
    } finally { if (mounted) setState(() => sendingSos = false); }
  }
  Future<void> call112() async {
    final uri = Uri(scheme: 'tel', path: '112');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); }
    else if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please dial 112 from your phone.'))); }
  }
  @override
  void dispose() { _sub?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ride safety')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.location_searching, size: 54),
      const SizedBox(height: 12),
      const Text('GPS live sharing', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      Text(status),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: tracking ? stopTracking : startTracking,
        icon: Icon(tracking ? Icons.stop : Icons.my_location),
        label: Text(tracking ? 'Stop GPS sharing' : 'Start GPS sharing')),
      const SizedBox(height: 28),
      const Text('Emergency help', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const Text('SOS saves your current location in this ride so the ride partner can view the alert in the app. It does not contact police or emergency services automatically.'),
      const SizedBox(height: 12),
      FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.red),
        onPressed: sendingSos ? null : sendSos,
        icon: const Icon(Icons.sos), label: Text(sendingSos ? 'Sending SOS…' : 'Send SOS alert')),
      OutlinedButton.icon(onPressed: call112, icon: const Icon(Icons.call), label: const Text('Call emergency number 112')),
      const SizedBox(height: 20),
      const Text('Important: GPS sharing currently works while this screen is active. Background/minimized tracking is not enabled yet. Do not rely on this app as your only emergency or safety method.', style: TextStyle(color: Colors.deepOrange)),
    ]),
  );
}


class MyRequests extends StatelessWidget {
  const MyRequests({super.key});
  @override
  Widget build(BuildContext context) {
    if (!signedIn) return const Center(child: Text('Sign-in required.'));
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Column(children: [
      const Padding(padding: EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text('My accepted rides', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)))),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('rides').where('acceptedPassengerUid', isEqualTo: uid).where('status', isEqualTo: 'booked').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('Could not load accepted rides. Check Firestore rules.'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('No accepted ride requests yet.'));
          return ListView(children: snap.data!.docs.map((d) {
            final x = d.data();
            return Card(child: ListTile(
              leading: const Icon(Icons.two_wheeler),
              title: Text('${x['originText']} → ${x['destinationText']}'),
              subtitle: Text('${x['departureText']} • Free ride'),
              trailing: IconButton(tooltip: 'Live location and SOS', icon: const Icon(Icons.map), onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => PassengerRide(rideId: d.id)));
              }),
            ));
          }).toList());
        },
      )),
    ]);
  }
}

class PassengerRide extends StatelessWidget {
  final String rideId;
  const PassengerRide({super.key, required this.rideId});
  @override
  Widget build(BuildContext context) {
    final ride = FirebaseFirestore.instance.collection('rides').doc(rideId);
    return Scaffold(
      appBar: AppBar(title: const Text('Ride live map & safety')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Rider live location', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: ride.collection('liveLocation').doc('current').snapshots(),
          builder: (context, snap) {
            final v = snap.data?.data();
            if (v == null || v['sharing'] != true) return const ListTile(leading: Icon(Icons.location_off), title: Text('Rider is not sharing location right now.'));
            final lat = (v['latitude'] as num).toDouble(), lng = (v['longitude'] as num).toDouble();
            return Card(child: ListTile(
              leading: const Icon(Icons.my_location),
              title: Text('Lat: ${lat.toStringAsFixed(5)}, Lng: ${lng.toStringAsFixed(5)}'),
              subtitle: Text('Accuracy: ${(v['accuracy'] as num?)?.round() ?? 0} m'),
              trailing: IconButton(icon: const Icon(Icons.directions), onPressed: () async {
                final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }),
            ));
          },
        ),
        const SizedBox(height: 20),
        const Text('SOS alerts', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: ride.collection('sos').orderBy('createdAt', descending: true).limit(10).snapshots(),
          builder: (context, snap) {
            if (snap.hasError) return const Text('Could not load SOS alerts.');
            if (!snap.hasData || snap.data!.docs.isEmpty) return const ListTile(leading: Icon(Icons.shield_outlined), title: Text('No SOS alerts for this ride.'));
            return Column(children: snap.data!.docs.map((d) {
              final a = d.data(); final lat = (a['latitude'] as num).toDouble(), lng = (a['longitude'] as num).toDouble();
              return Card(color: Colors.red.shade50, child: ListTile(
                leading: const Icon(Icons.sos, color: Colors.red),
                title: const Text('SOS ALERT', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                subtitle: Text('Location: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'),
                trailing: IconButton(icon: const Icon(Icons.map), onPressed: () async {
                  await launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng'), mode: LaunchMode.externalApplication);
                }),
              ));
            }).toList());
          },
        ),
        const SizedBox(height: 16),
        const Text('If there is immediate danger, call 112. This screen does not contact emergency services automatically.', style: TextStyle(color: Colors.deepOrange)),
      ]),
    );
  }
}

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}
class _ProfileState extends State<Profile> {
  final name = TextEditingController();
  bool loaded = false, busy = false;
  @override
  void dispose() { name.dispose(); super.dispose(); }
  Future<void> load() async {
    if (!signedIn || loaded) return;
    loaded = true;
    try {
      final d = await FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).get();
      name.text = (d.data()?['displayName'] as String?) ?? '';
      if (mounted) setState(() {});
    } catch (_) {}
  }
  Future<void> save() async {
    if (!signedIn || name.text.trim().isEmpty) return;
    setState(() => busy = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).set({'displayName': name.text.trim(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name saved.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save profile.')));
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    load();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18), const Center(child: CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36))),
      const SizedBox(height: 16),
      TextField(controller: name, maxLength: 40, decoration: const InputDecoration(labelText: 'Display name', border: OutlineInputBorder())),
      FilledButton(onPressed: busy ? null : save, child: Text(busy ? 'Saving…' : 'Save profile')),
      const ListTile(leading: Icon(Icons.lock_outline), title: Text('No OTP needed'), subtitle: Text('The app uses a private guest account.')),
      const ListTile(leading: Icon(Icons.warning_amber), title: Text('Safety limitation'), subtitle: Text('Guest profiles do not verify identity. SOS, live location sharing and report/block are not ready. Meet publicly and use your own judgement.')),
    ]);
  }
}
