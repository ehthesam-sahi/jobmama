class Job {
  final String id;
  final String employerId;
  final String title;
  final String description;
  final String location;
  final String salary;

  Job({
    required this.id,
    required this.employerId,
    required this.title,
    required this.description,
    required this.location,
    required this.salary,
  });

  factory Job.fromMap(Map<String, dynamic> m) => Job(
        id: m['id'].toString(),
        employerId: m['employer_id'].toString(),
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        location: m['location'] ?? '',
        salary: m['salary']?.toString() ?? '',
      );
}