import 'package:flutter/material.dart';
import '../../main.dart'; // for themeModeNotifier
import '../../services/auth_service.dart';
import '../candidate/resume_upload.dart';
import '../candidate/job_list_screen.dart';
import '../employer/job_post_screen.dart';
import '../employer/employer_analytics.dart';
import '../profile/simple_profile_screen.dart'; // ✅ added import

class HomeScreen extends StatelessWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('JobMama'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle theme',
            onPressed: () {
              final current = themeModeNotifier.value;
              themeModeNotifier.value = current == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.signOut();
            },
            tooltip: 'Logout',
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Candidate section
          const _Section(title: 'Candidate'),
          const ResumeUploadCard(),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.work),
            label: const Text('Browse jobs'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const JobListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.person),
            label: const Text('My Profile'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SimpleProfileScreen(isCandidate: true),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Employer section
          const _Section(title: 'Employer'),
          const Text('Post jobs and view applicants.'),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Post a job'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const JobPostScreen()),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.bar_chart),
            label: const Text('View analytics'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EmployerAnalyticsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.business),
            label: const Text('Employer Profile'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SimpleProfileScreen(isCandidate: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class ResumeUploadCard extends StatelessWidget {
  const ResumeUploadCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Upload resume'),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Go to upload'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ResumeUploadScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}