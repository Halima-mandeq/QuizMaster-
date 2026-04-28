import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: NetworkImage('https://via.placeholder.com/150'),
            backgroundColor: Color(0xFF6B38FB).withOpacity(0.1),
          ),
          SizedBox(height: 20),
          Text(
            user?['username'] ?? 'User Name',
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1F36),
            ),
          ),
          Text(
            user?['email'] ?? 'user@example.com',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
          SizedBox(height: 30),
          _buildStats(user),
          SizedBox(height: 30),
          _buildMenu(context),
        ],
      ),
    );
  }

  Widget _buildStats(Map<String, dynamic>? user) {
    return Row(
      children: [
        _buildStatItem("Total Score", "${user?['totalScore'] ?? 0}"),
        _buildStatItem("Level", "${user?['level'] ?? 1}"),
        _buildStatItem("Role", "${user?['role']?.toUpperCase() ?? 'USER'}"),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B38FB),
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu(BuildContext context) {
    return Column(
      children: [
        _buildMenuItem(Icons.edit, "Edit Profile", () {}),
        _buildMenuItem(Icons.logout, "Logout", () async {
          await Provider.of<AuthProvider>(context, listen: false).logout();
          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
        }, color: Colors.red),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color ?? Color(0xFF6B38FB)),
        title: Text(
          title,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: color ?? Color(0xFF1A1F36),
          ),
        ),
        trailing: Icon(Icons.chevron_right, size: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        tileColor: Colors.white,
      ),
    );
  }
}
