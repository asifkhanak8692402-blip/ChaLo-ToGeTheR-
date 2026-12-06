import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Travel together 👋', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Find someone travelling in your direction. Rides are free.'),
    const SizedBox(height: 24),
    Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: const [
      Icon(Icons.two_wheeler, size: 64, color: Color(0xFF11866A)),
      SizedBox(height: 12),
      Text('One destination. One bike. Two people.', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      SizedBox(height: 8),
      Text('Offer your empty pillion seat or find a ride nearby.', textAlign: TextAlign.center),
    ]))),
    const SizedBox(height: 12),
    const ListTile(leading: Icon(Icons.verified_user_outlined), title: Text('Verified profiles'),
      subtitle: Text('Verification workflow must be completed before public launch.')),
    const ListTile(leading: Icon(Icons.health_and_safety_outlined), title: Text('Safety first'),
      subtitle: Text('Helmet required for rider and passenger. One pillion only.')),
  ]);
}
