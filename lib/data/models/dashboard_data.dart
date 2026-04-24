/// Complete dashboard data returned by the mobile-dashboard endpoint.
class DashboardData {
  final StudentProfile profile;
  final int xp;
  final int weeklyXp;
  final int streak;
  final List<EnrolledCourse> courses;
  final List<Lab> labs;

  DashboardData({
    required this.profile,
    required this.xp,
    required this.weeklyXp,
    required this.streak,
    required this.courses,
    required this.labs,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      profile: StudentProfile.fromJson(json['profile'] ?? {}),
      xp: json['xp'] ?? 0,
      weeklyXp: json['weeklyXp'] ?? 0,
      streak: json['streak'] ?? 0,
      courses: (json['courses'] as List? ?? [])
          .map((c) => EnrolledCourse.fromJson(c))
          .toList(),
      labs: (json['labs'] as List? ?? [])
          .map((l) => Lab.fromJson(l))
          .toList(),
    );
  }
}

class StudentProfile {
  final String name;
  final String email;
  final String rollNumber;

  StudentProfile({
    required this.name,
    required this.email,
    required this.rollNumber,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      rollNumber: json['rollNumber'] ?? '',
    );
  }
}

class EnrolledCourse {
  final String id;
  final String title;
  final String courseCode;
  final String teacher;
  final int xpProgress;
  final int labsCompleted;
  final int totalLabs;
  final int progress;

  EnrolledCourse({
    required this.id,
    required this.title,
    required this.courseCode,
    required this.teacher,
    required this.xpProgress,
    required this.labsCompleted,
    required this.totalLabs,
    required this.progress,
  });

  factory EnrolledCourse.fromJson(Map<String, dynamic> json) {
    return EnrolledCourse(
      id: json['_id']?.toString() ?? '',
      title: json['title'] ?? '',
      courseCode: json['courseCode'] ?? '',
      teacher: json['teacher'] ?? 'Instructor',
      xpProgress: json['xpProgress'] ?? 0,
      labsCompleted: json['labsCompleted'] ?? 0,
      totalLabs: json['totalLabs'] ?? 0,
      progress: json['progress'] ?? 0,
    );
  }
}

class Lab {
  final String id;
  final String title;
  final int marks;
  final int totalTasks;
  final String? dueDate;
  final String? dueTime;
  final String courseId;
  final String course;
  final String courseCode;
  final bool hasSubmitted;
  final String status; // Pending, Submitted, Expired, Late Submitted
  final String? submittedAt;
  final double score;
  final int xpEarned;
  final int performance;

  Lab({
    required this.id,
    required this.title,
    required this.marks,
    required this.totalTasks,
    this.dueDate,
    this.dueTime,
    required this.courseId,
    required this.course,
    required this.courseCode,
    required this.hasSubmitted,
    required this.status,
    this.submittedAt,
    required this.score,
    required this.xpEarned,
    required this.performance,
  });

  factory Lab.fromJson(Map<String, dynamic> json) {
    return Lab(
      id: json['_id']?.toString() ?? '',
      title: json['title'] ?? '',
      marks: json['marks'] ?? 0,
      totalTasks: json['totalTasks'] ?? 0,
      dueDate: json['dueDate'],
      dueTime: json['dueTime'],
      courseId: json['courseId']?.toString() ?? '',
      course: json['course'] ?? '',
      courseCode: json['courseCode'] ?? '',
      hasSubmitted: json['hasSubmitted'] ?? false,
      status: json['status'] ?? 'Pending',
      submittedAt: json['submittedAt'],
      score: (json['score'] ?? 0).toDouble(),
      xpEarned: json['xpEarned'] ?? 0,
      performance: json['performance'] ?? 0,
    );
  }
}
