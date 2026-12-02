import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.account_circle, size: 80, color: Colors.indigo),
        Center(child: Text(user?.email ?? '-',
            style: const TextStyle(fontSize: 18))),
        const SizedBox(height: 24),
        FilledButton.icon(
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
          onPressed: () async {
            try {
              await Supabase.instance.client.auth.signOut();
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal keluar. Coba lagi.')));
              }
            }
          },
        ),
      ]),
    );
  }
}
