import 'package:flutter/material.dart';
import '../../core/theme/codezy_colors.dart';
import '../../data/models/dashboard_data.dart';

/// Course detail page showing:
/// - Course header with title, code, teacher
/// - Stats bar (Submitted / Pending / Expired / AVG Score)
/// - Assignment cards styled like the web dashboard
class CourseDetailScreen extends StatelessWidget {
  final EnrolledCourse course;
  final List<Lab> labs;
  final String studentId;

  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.labs,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final submitted = labs.where((l) => l.status == 'Submitted' || l.status == 'Late Submitted').length;
    final pending = labs.where((l) => l.status == 'Pending').length;
    final expired = labs.where((l) => l.status == 'Expired').length;
    final totalMarks = labs.fold<double>(0, (sum, l) => sum + l.marks);
    final scoredMarks = labs.fold<double>(0, (sum, l) => sum + l.score);
    final avgScore = totalMarks > 0 ? ((scoredMarks / totalMarks) * 100) : 0.0;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // Gradient app bar with course info
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: CodezyColors.primaryPurple,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: CodezyColors.mainGradient),
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(course.title,
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(course.courseCode, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, color: Colors.white70, size: 16),
                        const SizedBox(width: 6),
                        Text(course.teacher, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('${course.labsCompleted}/${course.totalLabs} Labs',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Stats bar
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  _StatBadge(value: '$submitted', label: 'SUBMITTED', bgColor: Colors.green.shade50, iconColor: Colors.green, icon: Icons.check_circle_outline),
                  _StatBadge(value: '$pending', label: 'PENDING', bgColor: Colors.amber.shade50, iconColor: Colors.amber.shade700, icon: Icons.pending_actions),
                  _StatBadge(value: '$expired', label: 'EXPIRED', bgColor: Colors.red.shade50, iconColor: Colors.red, icon: Icons.cancel_outlined),
                  _StatBadge(value: '${avgScore.toStringAsFixed(1)}%', label: 'AVG SCORE', bgColor: Colors.blue.shade50, iconColor: Colors.blue, icon: Icons.bar_chart),
                ],
              ),
            ),
          ),

          // Section title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text('Course Assignments',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
          ),

          // Lab assignment cards
          labs.isEmpty
              ? const SliverFillRemaining(
                  child: Center(child: Text('No assignments for this course.', style: TextStyle(color: Colors.grey))),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _AssignmentCard(lab: labs[i]),
                      childCount: labs.length,
                    ),
                  ),
                ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String value;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final IconData icon;

  const _StatBadge({
    required this.value,
    required this.label,
    required this.bgColor,
    required this.iconColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: iconColor, fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 8, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Lab lab;
  const _AssignmentCard({required this.lab});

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

  IconData get _statusIcon {
    switch (lab.status) {
      case 'Submitted':
        return Icons.check_circle;
      case 'Late Submitted':
        return Icons.warning_amber_rounded;
      case 'Expired':
        return Icons.cancel;
      default:
        return Icons.pending_actions;
    }
  }

  String get _statusLabel {
    if (lab.status == 'Submitted') return 'SUBMITTED';
    if (lab.status == 'Late Submitted') return 'LATE';
    return lab.status.toUpperCase();
  }

  String get _dateText {
    if (lab.hasSubmitted && lab.submittedAt != null) {
      try {
        final d = DateTime.parse(lab.submittedAt!);
        return 'SUBMITTED: ${_pad(d.day)}/${_pad(d.month)}/${d.year}';
      } catch (_) {
        return '';
      }
    }
    if (lab.dueDate != null) {
      try {
        final d = DateTime.parse(lab.dueDate!);
        final prefix = lab.status == 'Expired' ? 'EXPIRED' : 'DUE';
        return '$prefix: ${_pad(d.day)}/${_pad(d.month)}/${d.year}';
      } catch (_) {
        return '';
      }
    }
    return '';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  void _showOpenInWebDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.desktop_windows_outlined, size: 40, color: CodezyColors.primaryPurple),
        title: const Text('Open in Codezy Web'),
        content: const Text(
          'To view detailed results, write code, or re-attempt labs, please use the Codezy web app on your desktop for the full experience.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + status icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lab.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(lab.courseCode, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Icon(_statusIcon, color: _statusColor, size: 22),
            ],
          ),
          const SizedBox(height: 8),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _statusColor.withOpacity(0.3)),
            ),
            child: Text(_statusLabel,
                style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ),

          const SizedBox(height: 14),

          // Stats rows
          _infoRow('TOTAL TASKS', '${lab.totalTasks}'),
          const SizedBox(height: 6),
          _infoRow('MARKS', '${lab.marks}'),
          const SizedBox(height: 6),
          _infoRow('YOUR SCORE', '${lab.score.toStringAsFixed(0)}/${lab.marks}',
              valueColor: lab.hasSubmitted ? _statusColor : Colors.grey),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Date
          Row(
            children: [
              Icon(_statusIcon, size: 14, color: _statusColor),
              const SizedBox(width: 6),
              Text(_dateText,
                  style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),

          // Performance + actions for submitted
          if (lab.hasSubmitted) ...[
            const SizedBox(height: 8),
            Text('📈 PERFORMANCE: ${lab.performance}%',
                style: TextStyle(color: Colors.green.shade700, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showOpenInWebDialog(context),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View Details', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CodezyColors.textDark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showOpenInWebDialog(context),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Re-attempt', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Expired non-submitted labs
          if (lab.status == 'Expired' && !lab.hasSubmitted) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: null,
                icon: const Icon(Icons.cancel, size: 16),
                label: const Text('Lab Expired', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.grey.shade600,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w500)),
        Text(value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: valueColor ?? CodezyColors.textDark)),
      ],
    );
  }
}
