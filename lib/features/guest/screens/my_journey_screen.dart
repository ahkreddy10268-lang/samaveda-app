import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

class MyJourneyScreen extends StatelessWidget {
  const MyJourneyScreen({super.key, this.onViewIntroduction});

  /// Replays the onboarding introduction.
  final VoidCallback? onViewIntroduction;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My Journey')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.route_outlined, size: 58, color: AppColors.maroon),
          const SizedBox(height: 18),
          Text(
            'Your musical journey starts here',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Personal learning progress becomes available through the appropriate student account.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () {},
            child: const Text('Sign in / Register'),
          ),
          if (onViewIntroduction != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onViewIntroduction,
              child: const Text('View introduction'),
            ),
          ],
        ],
      ),
    ),
  );
}
