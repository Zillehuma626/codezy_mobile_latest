import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/codezy_colors.dart';
import '../../data/models/dashboard_data.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../profile/profile_screen.dart';
import '../courses/course_detail_screen.dart';
import '../labs/all_labs_screen.dart';
import '../notifications/notification_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dash = context.watch<DashboardProvider>();
    final notifProvider = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const CodezyLogo(),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: CodezyColors.textDark),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationScreen()),
                ),
              ),
              if (notifProvider.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      notifProvider.unreadCount > 9 ? '9+' : '${notifProvider.unreadCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: CircleAvatar(
                backgroundColor: CodezyColors.inputFill,
                child: Text(
                  _getInitials(dash.profile?.name ?? auth.user?.fullName ?? ''),
                  style: const TextStyle(color: CodezyColors.primaryPurple, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )
        ],
      ),
      body: dash.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dash.error != null
              ? _buildErrorState(context, dash, auth)
              : RefreshIndicator(
                  onRefresh: () => dash.refreshDashboard(auth.user!.id),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WelcomeBanner(
                          name: dash.profile?.name ?? auth.user?.fullName ?? 'Student',
                          xp: dash.xp,
                          weeklyXp: dash.weeklyXp,
                          streak: dash.streak,
                        ),
                        const SizedBox(height: 24),

                        // Enrolled Courses
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text("Enrolled Courses",
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 12),

                        if (dash.courses.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text("No enrolled courses yet.", style: TextStyle(color: Colors.grey)),
                          )
                        else
                          SizedBox(
                            height: 230,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.only(left: 16),
                              itemCount: dash.courses.length,
                              itemBuilder: (ctx, i) {
                                final course = dash.courses[i];
                                return CourseCard(
                                  course: course,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CourseDetailScreen(
                                        course: course,
                                        labs: dash.allLabs.where((l) => l.courseId == course.id).toList(),
                                        studentId: auth.user!.id,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Your Labs
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Your Labs",
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AllLabsScreen()),
                                ),
                                child: const Text("View All Labs"),
                              ),
                            ],
                          ),
                        ),

                        if (dash.recentLabs.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text("No labs available yet.", style: TextStyle(color: Colors.grey)),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              children: dash.recentLabs.map((lab) => LabTile(lab: lab)).toList(),
                            ),
                          ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildErrorState(BuildContext context, DashboardProvider dash, AuthProvider auth) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(dash.error ?? 'Something went wrong', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => dash.loadDashboard(auth.user!.id),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }
}

// ===========================
// SUB-WIDGETS
// ===========================

class WelcomeBanner extends StatelessWidget {
  final String name;
  final int xp;
  final int weeklyXp;
  final int streak;

  const WelcomeBanner({
    super.key,
    required this.name,
    required this.xp,
    required this.weeklyXp,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: CodezyColors.mainGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: CodezyColors.primaryPurple.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Welcome back, $name! 👋",
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Ready to continue your learning journey?",
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatChip(
                Icons.flash_on,
                '${_formatNumber(xp)} XP',
                weeklyXp > 0 ? '+$weeklyXp this week' : 'Keep going!',
              ),
              const SizedBox(width: 12),
              _buildStatChip(
                Icons.local_fire_department,
                '$streak Day Streak',
                streak >= 5 ? 'Keep it up!' : 'Build your streak!',
              ),
            ],
          )
        ],
      ),
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}k';
    return n.toString();
  }

  Widget _buildStatChip(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.yellowAccent, size: 20),
                const SizedBox(width: 8),
                Flexible(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final EnrolledCourse course;
  final VoidCallback onTap;

  const CourseCard({super.key, required this.course, required this.onTap});

  Color get _accentColor {
    final hash = course.courseCode.hashCode;
    final colors = [Colors.blueAccent, Colors.teal, Colors.purpleAccent, Colors.orange, Colors.indigo];
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final progress = course.totalLabs > 0 ? course.labsCompleted / course.totalLabs : 0.0;

    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(course.courseCode, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: _accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.science_outlined, color: _accentColor, size: 20),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(course.teacher, style: const TextStyle(fontSize: 12, color: Colors.grey), overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const Spacer(),
          Text("XP Progress", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade100,
            color: CodezyColors.textDark,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: CodezyColors.primaryPurple.withOpacity(0.5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("View Course", style: TextStyle(color: CodezyColors.primaryPurple, fontSize: 12)),
            ),
          )
        ],
      ),
    );
  }
}

class LabTile extends StatelessWidget {
  final Lab lab;

  const LabTile({super.key, required this.lab});

  Color get _statusColor {
    switch (lab.status) {
      case 'Submitted':
        return Colors.green;
      case 'Late Submitted':
        return Colors.orange;
      case 'Expired':
        return Colors.red;
      default:
        return Colors.amber.shade700;
    }
  }

  String get _statusLabel {
    switch (lab.status) {
      case 'Submitted':
        return 'Completed';
      case 'Late Submitted':
        return 'Late Submitted';
      case 'Expired':
        return 'Expired';
      default:
        return 'Pending';
    }
  }

  String get _metaText {
    if (lab.hasSubmitted) {
      return 'Score: ${lab.score.toStringAsFixed(0)}/${lab.marks}';
    }
    if (lab.status == 'Expired') return 'Deadline passed';
    if (lab.dueDate != null) {
      try {
        final due = DateTime.parse(lab.dueDate!);
        final now = DateTime.now();
        final diff = due.difference(now).inDays;
        if (diff > 0) return 'Due in $diff day${diff > 1 ? 's' : ''}';
        return 'Due today';
      } catch (_) {
        return 'Pending';
      }
    }
    return 'Pending';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(lab.title, style: const TextStyle(fontWeight: FontWeight.bold))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(_statusLabel,
                    style: TextStyle(color: _statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${lab.course} • ${lab.courseCode}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    lab.hasSubmitted ? Icons.check_circle_outline : Icons.calendar_today,
                    size: 14,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(_metaText, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              if (lab.status == 'Pending')
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CodezyColors.primaryPurple,
                    minimumSize: const Size(80, 30),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text("Start Lab", style: TextStyle(fontSize: 10)),
                )
              else
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      minimumSize: Size.zero, padding: EdgeInsets.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: const Text("View Details", style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
            ],
          )
        ],
      ),
    );
  }
}

class CodezyLogo extends StatelessWidget {
  const CodezyLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text("< /> ",
            style: TextStyle(color: CodezyColors.primaryPurple, fontWeight: FontWeight.w900, fontSize: 20)),
        const Text("Codezy",
            style: TextStyle(color: CodezyColors.primaryPurple, fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(width: 4),
        Icon(Icons.auto_awesome, color: Colors.amber[400], size: 18),
      ],
    );
  }
}