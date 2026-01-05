import '../core/supabase_client.dart';
import '../models/job_model.dart';

class JobService {
  static const table = 'jobs';

  Future<List<Job>> fetchJobs() async {
    final res = await supabase.from(table).select().order('id', ascending: false);
    return (res as List).map((e) => Job.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> createJob({
    required String title,
    required String description,
    required String location,
    required String salary,
  }) async {
    final employerId = supabase.auth.currentUser?.id;
    if (employerId == null) throw Exception('Not authenticated');

    await supabase.from(table).insert({
      'employer_id': employerId,
      'title': title,
      'description': description,
      'location': location,
      'salary': salary,
    });
  }
}