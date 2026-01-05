import 'package:flutter/material.dart';
import '../../services/job_service.dart';
import '../../services/application_service.dart';
import '../../models/job_model.dart';

class EmployerAnalyticsScreen extends StatefulWidget {
  const EmployerAnalyticsScreen({super.key});

  @override
  State<EmployerAnalyticsScreen> createState() => _EmployerAnalyticsScreenState();
}

class _EmployerAnalyticsScreenState extends State<EmployerAnalyticsScreen> {
  final jobService = JobService();
  final appService = ApplicationService();

  bool loading = true;
  List<Job> jobs = [];
  final Map<String, int> applicantCounts = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => loading = true);
    try {
      final fetched = await jobService.fetchJobs();
      jobs = fetched;

      // fetch applicant counts per job
      for (final job in jobs) {
        final count = await appService.countApplicantsForJob(job.id);
        applicantCounts[job.id] = count;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load analytics: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employer analytics')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : jobs.isEmpty
              ? const Center(child: Text('No jobs posted yet'))
              : ListView.builder(
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    final count = applicantCounts[job.id] ?? 0;
                    return ListTile(
                      title: Text(job.title),
                      subtitle: Text(job.location),
                      trailing: Chip(
                        label: Text('$count applicants'),
                      ),
                    );
                  },
                ),
    );
  }
}