import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/codezy_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dash = context.watch<DashboardProvider>();
    final profile = dash.profile;
    final name = profile?.name ?? auth.user?.fullName ?? 'Student';
    final email = profile?.email ?? auth.user?.email ?? '';
    final labsDone = dash.allLabs.where((l) => l.hasSubmitted).length;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(name),
            const SizedBox(height: 60),
            _buildUserInfo(name, email),
            const SizedBox(height: 24),
            _buildStatsRow(labsDone, dash.xp),
            const SizedBox(height: 24),
            _buildMenuOptions(context),
            const SizedBox(height: 30),
            _buildLogoutButton(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }

  Widget _buildHeader(String name) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: 180,
          decoration: const BoxDecoration(
            gradient: CodezyColors.mainGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: CodezyColors.inputFill,
              child: Text(_getInitials(name),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: CodezyColors.primaryPurple)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo(String name, String email) {
    return Column(
      children: [
        Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: CodezyColors.textDark)),
        const SizedBox(height: 4),
        Text(email, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildStatsRow(int labsDone, int xp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('$labsDone', "Labs Done"),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildStatItem(_formatXp(xp), "Total XP"),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          _buildStatItem("—", "Class Rank"),
        ],
      ),
    );
  }

  String _formatXp(int xp) {
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(xp % 1000 == 0 ? 0 : 1)}k';
    return xp.toString();
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: CodezyColors.primaryPurple)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildMenuOptions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Column(
          children: [
            _buildListTile(Icons.person_outline, "Edit Profile", () {}),
            const Divider(height: 1),
            _buildListTile(Icons.notifications_outlined, "Notifications", () {}),
            const Divider(height: 1),
            _buildListTile(Icons.shield_outlined, "Security & Privacy", () {}),
            const Divider(height: 1),
            _buildListTile(Icons.help_outline, "Help & Support", () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: CodezyColors.primaryPurple),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Log Out'),
              content: const Text('Are you sure you want to log out?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
                ),
              ],
            ),
          );

          if (confirm == true && context.mounted) {
            await context.read<NotificationProvider>().cleanup();
            if (context.mounted) {
              await context.read<AuthProvider>().logout();
            }
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          }
        },
        icon: const Icon(Icons.logout, color: Colors.redAccent),
        label: const Text("Log Out", style: TextStyle(color: Colors.redAccent)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}