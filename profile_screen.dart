import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 42)),
      const SizedBox(height: 12),
      Center(child: Text(user?.phoneNumber ?? 'Phone verified account',
        style: Theme.of(context).textTheme.titleLarge)),
      const Center(child: Text('Phone authentication completed')),
      const SizedBox(height: 20),
      const ListTile(leading: Icon(Icons.badge_outlined), title: Text('Identity verification'),
        subtitle: Text('Not yet implemented — required before public rides.')),
      const ListTile(leading: Icon(Icons.contact_emergency_outlined), title: Text('Emergency contacts'),
        subtitle: Text('Configure trusted contacts in a future release.')),
      const ListTile(leading: Icon(Icons.policy_outlined), title: Text('Terms and privacy'),
        subtitle: Text('Publish reviewed policies before launch.')),
    ]);
  }
}
