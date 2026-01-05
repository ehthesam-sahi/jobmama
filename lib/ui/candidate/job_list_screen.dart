import 'package:flutter/material.dart';
import '../../services/job_service.dart';
import '../../services/application_service.dart';
import '../../models/job_model.dart';
import '../common/custom_button.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({super.key});

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  final jobService = JobService();
  final appService = ApplicationService();
  List<Job> jobs = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() => loading = true);
    try {
      final res = await jobService.fetchJobs();
      setState(() => jobs = res);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load jobs: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _apply(String jobId) async {
    try {
      await appService.applyForJob(jobId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applied successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Apply failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Jobs')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : jobs.isEmpty
              ? const Center(child: Text('No jobs available'))
              : ListView.builder(
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(job.title,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(job.description),
                            const SizedBox(height: 4),
                            Text('Location: ${job.location}'),
                            Text('Salary: ${job.salary}'),
                            const SizedBox(height: 8),
                            CustomButton(
                              label: 'Apply',
                              onPressed: () => _apply(job.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}