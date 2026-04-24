/// Model for a backend notification.
class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final String? courseId;
  final String? labId;
  final String? teacherName;
  final String? dueDate;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.courseId,
    this.labId,
    this.teacherName,
    this.dueDate,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['_id']?.toString() ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'LAB_CREATED',
      courseId: json['course']?.toString(),
      labId: json['lab']?.toString(),
      teacherName: json['teacherName'],
      dueDate: json['dueDate'],
      isRead: json['isRead'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      courseId: courseId,
      labId: labId,
      teacherName: teacherName,
      dueDate: dueDate,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
