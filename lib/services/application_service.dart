import '../core/supabase_client.dart';

class ApplicationService {
  static const table = 'applications';

  /// Candidate applies for a job
  Future<void> applyForJob(String jobId) async {
    final candidateId = supabase.auth.currentUser?.id;
    if (candidateId == null) throw Exception('Not authenticated');

    await supabase.from(table).insert({
      'job_id': jobId,
      'candidate_id': candidateId,
      'status': 'applied',
      'date_applied': DateTime.now().toIso8601String(),
    });
  }

  /// Employer counts applicants for a job
  Future<int> countApplicantsForJob(String jobId) async {
    final res = await supabase
        .from(table)
        .select('id')
        .eq('job_id', jobId);

    return res.length;
  }

  /// Candidate fetches their applications
  Future<List<Map<String, dynamic>>> fetchMyApplications() async {
    final candidateId = supabase.auth.currentUser?.id;
    if (candidateId == null) throw Exception('Not authenticated');

    final res = await supabase
        .from(table)
        .select()
        .eq('candidate_id', candidateId)
        .order('date_applied', ascending: false);

    return (res as List).map((e) => e as Map<String, dynamic>).toList();
  }
}