import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  String? verificationId;
  bool sending = false;

  Future<void> sendCode() async {
    final value = phone.text.trim();
    if (!value.startsWith('+') || value.length < 10) {
      _message('Enter phone with country code, e.g. +91XXXXXXXXXX');
      return;
    }
    setState(() => sending = true);
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: value,
      verificationCompleted: (credential) async => _signIn(credential),
      verificationFailed: (e) => _message(e.message ?? 'Phone verification failed'),
      codeSent: (id, _) {
        setState(() { verificationId = id; sending = false; });
        _message('OTP sent. Check your phone.');
      },
      codeAutoRetrievalTimeout: (id) => verificationId = id,
    );
    if (mounted) setState(() => sending = false);
  }

  Future<void> verifyCode() async {
    if (verificationId == null || otp.text.trim().length < 6) {
      _message('Enter the 6-digit OTP first');
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId!, smsCode: otp.text.trim());
    await _signIn(credential);
  }

  Future<void> _signIn(PhoneAuthCredential credential) async {
    try {
      final result = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user!;
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'phoneNumber': user.phoneNumber,
        'displayName': user.displayName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'role': 'both',
        'verificationStatus': 'unverified',
      }, SetOptions(merge: true));
    } on FirebaseAuthException catch (e) {
      _message(e.message ?? 'Could not sign in');
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.two_wheeler, size: 64, color: Color(0xFF11866A)),
          const SizedBox(height: 12),
          Text('Chalo Together', textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const Text('One destination. One bike. Two people.',
            textAlign: TextAlign.center),
          const SizedBox(height: 32),
          TextField(controller: phone, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile number', hintText: '+91XXXXXXXXXX')),
          const SizedBox(height: 12),
          FilledButton(onPressed: sending ? null : sendCode,
            child: Text(sending ? 'Sending…' : 'Send OTP')),
          if (verificationId != null) ...[
            const SizedBox(height: 16),
            TextField(controller: otp, keyboardType: TextInputType.number,
              maxLength: 6, decoration: const InputDecoration(labelText: '6-digit OTP')),
            FilledButton(onPressed: verifyCode, child: const Text('Verify and continue')),
          ],
          const SizedBox(height: 20),
          const Text('By continuing, you agree to the app terms and privacy policy (to be published before public launch).',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        ]),
      ),
    ))),
  );
}
