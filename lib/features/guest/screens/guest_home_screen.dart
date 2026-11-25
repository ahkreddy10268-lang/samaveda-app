import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../widgets/demo_cta.dart';
import '../widgets/section_heading.dart';

class GuestHomeScreen extends StatelessWidget {
  const GuestHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        sliver: SliverList.list(children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: AppColors.maroon, borderRadius: BorderRadius.circular(13)),
              child: const Icon(Icons.music_note, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('SaMaVeDa', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.maroon)),
              const Text('MUSIC ACADEMY', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: AppColors.muted, fontWeight: FontWeight.w700)),
            ]),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle_outlined), tooltip: 'Sign in'),
          ]),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [AppColors.maroon, AppColors.maroonDark],
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('THE ART OF INDIAN CLASSICAL MUSIC', style: TextStyle(color: AppColors.gold, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const Text('Begin Your\nMusical Journey', style: TextStyle(color: Colors.white, fontSize: 30, height: 1.12, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              const Text('Discover the learning experience at SaMaVeDa Music Academy.', style: TextStyle(color: Colors.white70, height: 1.5)),
              const SizedBox(height: 20),
              const DemoCta(),
            ]),
          ),
          const SizedBox(height: 28),
          const SectionHeading(title: 'Explore Our Courses'),
          const SizedBox(height: 12),
          const _CourseTile(title: 'Vocal', subtitle: 'Explore vocal music learning', icon: Icons.graphic_eq),
          const SizedBox(height: 10),
          const _CourseTile(title: 'Violin', subtitle: 'Explore violin learning', icon: Icons.music_note),
          const SizedBox(height: 10),
          const _CourseTile(title: 'Keyboard', subtitle: 'Explore keyboard learning', icon: Icons.piano),
          const SizedBox(height: 28),
          const SectionHeading(title: 'Our Branches'),
          const SizedBox(height: 10),
          const _BranchChips(),
          const SizedBox(height: 24),
          const DemoCta(),
        ]),
      ),
    ],
  );
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.title, required this.subtitle, required this.icon});
  final String title, subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 46, height: 46,
        decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
        child: Icon(icon, color: AppColors.maroon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    ),
  );
}

class _BranchChips extends StatelessWidget {
  const _BranchChips();
  @override
  Widget build(BuildContext context) {
    const branches = ['Gachibowli', 'Kondapur', 'Nallagandla', 'Miyapur', 'Madinaguda'];
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: branches.map((name) => Chip(
        label: Text(name), backgroundColor: AppColors.paper,
        side: const BorderSide(color: AppColors.line),
      )).toList(),
    );
  }
}
