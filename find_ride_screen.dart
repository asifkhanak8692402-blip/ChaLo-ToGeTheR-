import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FindRideScreen extends StatefulWidget {
  const FindRideScreen({super.key});
  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  final destination = TextEditingController();
  String query = '';

  @override
  void dispose() { destination.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      TextField(controller: destination, decoration: const InputDecoration(
        labelText: 'Destination', hintText: 'e.g. Secunderabad',
        prefixIcon: Icon(Icons.place_outlined))),
      const SizedBox(height: 10),
      FilledButton(onPressed: () => setState(() => query = destination.text.trim()),
        child: const Text('Search rides')),
    ])),
    Expanded(child: query.isEmpty
      ? const Center(child: Text('Enter a destination to find rides.'))
      : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('rides')
          .where('status', isEqualTo: 'open').limit(50).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Could not load rides.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs.where((d) =>
            (d.data()['destinationText'] as String? ?? '').toLowerCase().contains(query.toLowerCase())).toList();
          if (docs.isEmpty) return const Center(child: Text('No matching rides found yet.'));
          return ListView.builder(itemCount: docs.length, itemBuilder: (context, i) {
            final ride = docs[i].data();
            return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(leading: const Icon(Icons.two_wheeler),
                title: Text('${ride['originText']} → ${ride['destinationText']}'),
                subtitle: Text('${ride['departureText']} • 1 seat • Free')));
          });
        },
      )),
  ]);
}
