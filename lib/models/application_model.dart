class Application {
  final String id;
  final String jobId;
  final String candidateId;
  final String status;
  final DateTime dateApplied;

  Application({
    required this.id,
    required this.jobId,
    required this.candidateId,
    required this.status,
    required this.dateApplied,
  });

  factory Application.fromMap(Map<String, dynamic> m) => Application(
        id: m['id'].toString(),
        jobId: m['job_id'].toString(),
        candidateId: m['candidate_id'].toString(),
        status: m['status'] ?? 'applied',
        dateApplied: DateTime.tryParse(m['date_applied'] ?? '') ?? DateTime.now(),
      );
}