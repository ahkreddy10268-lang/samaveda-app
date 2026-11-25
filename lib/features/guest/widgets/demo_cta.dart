import 'package:flutter/material.dart';

class DemoCta extends StatelessWidget {
  const DemoCta({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: onPressed ?? () => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DemoRequestScreen()),
    ),
    icon: const Icon(Icons.event_available_outlined),
    label: const Text('Book a Free Demo Class'),
  );
}

class DemoRequestScreen extends StatelessWidget {
  const DemoRequestScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book a Free Demo Class')),
    body: const Padding(
      padding: EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Start your musical journey', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        Text('The production booking flow will guide you through course, branch, available appointment and contact details.'),
        SizedBox(height: 16),
        Text('Live appointment availability and booking confirmation will be connected after academy booking rules are confirmed.'),
      ]),
    ),
  );
}
