import 'package:flutter/material.dart';
import '../../services/job_service.dart';
import '../common/custom_button.dart';
import '../common/custom_textfield.dart';

class JobPostScreen extends StatefulWidget {
  const JobPostScreen({super.key});

  @override
  State<JobPostScreen> createState() => _JobPostScreenState();
}

class _JobPostScreenState extends State<JobPostScreen> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final locCtrl = TextEditingController();
  final salaryCtrl = TextEditingController();
  bool loading = false;

  final service = JobService();

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    locCtrl.dispose();
    salaryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => loading = true);
    try {
      await service.createJob(
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        location: locCtrl.text.trim(),
        salary: salaryCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job posted successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post a Job')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            CustomTextField(controller: titleCtrl, hint: 'Job title'),
            const SizedBox(height: 12),
            CustomTextField(controller: descCtrl, hint: 'Description'),
            const SizedBox(height: 12),
            CustomTextField(controller: locCtrl, hint: 'Location'),
            const SizedBox(height: 12),
            CustomTextField(controller: salaryCtrl, hint: 'Salary'),
            const SizedBox(height: 16),
            CustomButton(label: 'Publish', onPressed: _submit, loading: loading),
          ],
        ),
      ),
    );
  }
}