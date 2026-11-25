import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});
  static const courses = [
    ('Vocal', 'Discover vocal music learning.'),
    ('Violin', 'Discover violin learning.'),
    ('Keyboard', 'Discover keyboard learning.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Courses')),
    body: ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final course = courses[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(backgroundColor: AppColors.ivory, child: Icon(Icons.music_note, color: AppColors.maroon)),
            title: Text(course.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(course.$2)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => CourseDetailScreen(name: course.$1, description: course.$2),
            )),
          ),
        );
      },
    ),
  );
}

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.name, required this.description});
  final String name, description;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(name)),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(description),
        const SizedBox(height: 20),
        const Text('Course curriculum, levels, duration and eligibility will be added after academy details are confirmed.'),
        const Spacer(),
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Scaffold(
            body: Center(child: Text('Free demo booking flow will be connected next.')),
          ))),
          child: const Text('Book a Free Demo Class'),
        ),
      ]),
    ),
  );
}
