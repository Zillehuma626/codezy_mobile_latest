import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/codezy_colors.dart';
import '../../data/models/dashboard_data.dart';
import '../../providers/dashboard_provider.dart';

/// Full-screen view of all labs with course and status filtering.
class AllLabsScreen extends StatelessWidget {
  const AllLabsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: CodezyColors.textDark),
          onPressed: () {
            context.read<DashboardProvider>().clearFilters();
            Navigator.pop(context);
          },
        ),
        title: const Text('All Labs', style: TextStyle(color: CodezyColors.textDark, fontWeight: FontWeight.bold)),
      ),
      body: Consumer<DashboardProvider>(
        builder: (_, dash, __) {
          final labs = dash.filteredLabs;

          return Column(
            children: [
              // Filter bar
              _FilterBar(
                courses: dash.courseFilterOptions,
                selectedCourseId: dash.selectedCourseFilter,
                selectedStatus: dash.selectedStatusFilter,
                onCourseChanged: (id) => dash.setCourseFilter(id),
                onStatusChanged: (status) => dash.setStatusFilter(status),
                onClear: () => dash.clearFilters(),
              ),

              // Stats summary
              _LabStatsSummary(labs: dash.allLabs),

              // Lab list
              Expanded(
                child: labs.isEmpty
                    ? const Center(child: Text('No labs match the current filters.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: labs.length,
                        itemBuilder: (ctx, i) => _LabCard(lab: labs[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<EnrolledCourse> courses;
  final String? selectedCourseId;
  final String? selectedStatus;
  final ValueChanged<String?> onCourseChanged;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onClear;

  const _FilterBar({
    required this.courses,
    this.selectedCourseId,
    this.selectedStatus,
    required this.onCourseChanged,
    required this.onStatusChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Course filter
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: CodezyColors.inputFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCourseId,
                  isExpanded: true,
                  hint: const Text('All Courses', style: TextStyle(fontSize: 13)),
                  style: const TextStyle(fontSize: 13, color: CodezyColors.textDark),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Courses')),
                    ...courses.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.title, overflow: TextOverflow.ellipsis),
                        )),
                  ],
                  onChanged: onCourseChanged,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Status filter
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: CodezyColors.inputFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedStatus,
                  isExpanded: true,
                  hint: const Text('All Status', style: TextStyle(fontSize: 13)),
                  style: const TextStyle(fontSize: 13, color: CodezyColors.textDark),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All Status')),
                    DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Expired', child: Text('Expired')),
                  ],
                  onChanged: onStatusChanged,
                ),
              ),
            ),
          ),

          if (selectedCourseId != null || selectedStatus != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
              onPressed: onClear,
              tooltip: 'Clear filters',
            ),
          ],
        ],
      ),
    );
  }
}

class _LabStatsSummary extends StatelessWidget {
  final List<Lab> labs;
  const _LabStatsSummary({required this.labs});

  @override
  Widget build(BuildContext context) {
    final submitted = labs.where((l) => l.status == 'Submitted' || l.status == 'Late Submitted').length;
    final pending = labs.where((l) => l.status == 'Pending').length;
    final expired = labs.where((l) => l.status == 'Expired').length;
    final totalMarks = labs.fold<double>(0, (sum, l) => sum + l.marks);
    final scoredMarks = labs.fold<double>(0, (sum, l) => sum + l.score);
    final avgScore = totalMarks > 0 ? ((scoredMarks / totalMarks) * 100) : 0.0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(value: '$submitted', label: 'SUBMITTED', color: Colors.green),
          _StatItem(value: '$pending', label: 'PENDING', color: Colors.amber.shade700),
          _StatItem(value: '$expired', label: 'EXPIRED', color: Colors.red),
          _StatItem(value: '${avgScore.toStringAsFixed(1)}%', label: 'AVG SCORE', color: Colors.blue),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _LabCard extends StatelessWidget {
  final Lab lab;
  const _LabCard({required this.lab});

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

  String get _formattedDate {
    if (lab.hasSubmitted && lab.submittedAt != null) {
      try {
        final d = DateTime.parse(lab.submittedAt!);
        return 'SUBMITTED: ${_pad(d.day)}/${_pad(d.month)}/${d.year}';
      } catch (_) {
        return 'SUBMITTED';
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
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
            ),
            child: Text(_statusLabel,
                style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),

          // Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TOTAL TASKS', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              Text('${lab.totalTasks}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('MARKS', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              Text('${lab.marks}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('YOUR SCORE', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              Text('${lab.score.toStringAsFixed(0)}/${lab.marks}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: lab.hasSubmitted ? _statusColor : Colors.grey,
                  )),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Date + action row
          Row(
            children: [
              Icon(_statusIcon, size: 14, color: _statusColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(_formattedDate,
                    style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),

          // Performance + action buttons for submitted labs
          if (lab.hasSubmitted) ...[
            const SizedBox(height: 8),
            Text('📈 PERFORMANCE: ${lab.performance}%',
                style: TextStyle(color: Colors.green.shade700, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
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

          // Expired labs show disabled button
          if (lab.status == 'Expired' && !lab.hasSubmitted) ...[
            const SizedBox(height: 10),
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
}
