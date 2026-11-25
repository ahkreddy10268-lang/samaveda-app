import 'package:material_ui/material_ui.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Events')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Text(
          'Academy events and workshops will appear here when approved event information is available.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
