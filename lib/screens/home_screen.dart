import 'package:flutter/material.dart';

import '../widgets/empty_message.dart';
import 'correspondents_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dearly'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Correspondentes',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CorrespondentsScreen()),
            ),
          ),
        ],
      ),
      body: const EmptyMessage(
        icon: Icons.mail_outline,
        message: 'Nenhuma carta ainda.\nUma mensagem passa, uma carta fica.',
      ),
    );
  }
}
