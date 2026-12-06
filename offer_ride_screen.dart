import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key});
  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  final from = TextEditingController();
  final to = TextEditingController();
  final time = TextEditingController();
  bool busy = false;

  Future<void> publish() async {
    if (from.text.trim().isEmpty || to.text.trim().isEmpty || time.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill pickup, destination and departure time.')));
      return;
    }
    setState(() => busy = true);
    try {
      await FirebaseFirestore.instance.collection('rides').add({
        'riderUid': FirebaseAuth.instance.currentUser!.uid,
        'originText': from.text.trim(),
        'destinationText': to.text.trim(),
        'departureText': time.text.trim(),
        'availableSeats': 1,
        'status': 'open',
        'isFree': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      from.clear(); to.clear(); time.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ride published. Backend rules still need production review.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not publish: $e')));
    } finally { if (mounted) setState(() => busy = false); }
  }

  @override
  void dispose() { from.dispose(); to.dispose(); time.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Offer a ride', style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 16),
    TextField(controller: from, decoration: const InputDecoration(labelText: 'Pickup area')),
    const SizedBox(height: 12),
    TextField(controller: to, decoration: const InputDecoration(labelText: 'Destination')),
    const SizedBox(height: 12),
    TextField(controller: time, decoration: const InputDecoration(labelText: 'Departure date and time', hintText: 'e.g. 06 Dec, 8:00 AM')),
    const SizedBox(height: 12),
    const ListTile(leading: Icon(Icons.event_seat), title: Text('1 pillion seat'), subtitle: Text('Free — no fare or commission')),
    FilledButton(onPressed: busy ? null : publish, child: Text(busy ? 'Publishing…' : 'Publish ride')),
  ]);
}
