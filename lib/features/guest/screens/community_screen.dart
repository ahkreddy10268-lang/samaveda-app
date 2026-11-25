import 'package:material_ui/material_ui.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Community')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Text(
          'Public community highlights will appear here. Student-only and alumni-only groups are not shown to guests.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
