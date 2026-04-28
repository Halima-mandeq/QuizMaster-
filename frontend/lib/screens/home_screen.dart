import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/auth_provider.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _showAllCategories = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<QuizProvider>(context, listen: false).fetchCategories());
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    final List<Widget> _pages = [
      _buildHomeContent(quizProvider, user),
      LeaderboardScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Icon(Icons.grid_view_rounded, color: Color(0xFF6B38FB)),
        ),
        title: Text(
          'QuizMaster',
          style: GoogleFonts.outfit(
            color: Color(0xFF6B38FB),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${user?['username'] ?? 'default'}'),
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_filled, 'Home'),
            _buildNavItem(1, Icons.bar_chart_rounded, 'Leaderboard'),
            _buildNavItem(2, Icons.person_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF6B38FB).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? Color(0xFF6B38FB) : Colors.grey[400]),
            if (isSelected) SizedBox(height: 4),
            if (isSelected) Text(label, style: GoogleFonts.outfit(color: Color(0xFF6B38FB), fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(QuizProvider quizProvider, Map<String, dynamic>? user) {
    final categories = quizProvider.categories;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "QUIZ CATEGORIES",
            style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36)),
          ),
          SizedBox(height: 8),
          Text(
            "Choose a category to start your daily challenge.",
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 24),
          _buildSearchBar(),
          SizedBox(height: 32),
          
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: _showAllCategories 
                ? categories.length 
                : (categories.length > 2 ? 3 : categories.length),
            itemBuilder: (context, index) {
              if (!_showAllCategories && index == 2 && categories.length > 2) {
                return _buildMoreCard(onTap: () {
                  setState(() => _showAllCategories = true);
                });
              }
              
              if (index < categories.length) {
                final cat = categories[index];
                return _buildCategoryCard(
                  cat['title'], 
                  '${cat['questionCount'] ?? 0} Qs', 
                  _parseColor(cat['colorHex'] ?? '#6B38FB'), 
                  _parseIcon(cat['iconName'] ?? 'grid_view_rounded'), 
                  onTap: () {
                    quizProvider.startQuizByCategory(cat['title']);
                    Navigator.pushNamed(context, '/quiz');
                  }
                );
              }
              return SizedBox.shrink();
            },
          ),
          
          SizedBox(height: 32),
          _buildDailyChallengeCard(),
          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search categories...',
          hintStyle: GoogleFonts.outfit(color: Colors.grey[400]),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, String subtitle, Color color, IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title, 
                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(subtitle, style: GoogleFonts.outfit(color: Colors.white70, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreCard({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!, style: BorderStyle.solid),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline_rounded, color: Colors.grey[400], size: 20),
            SizedBox(width: 8),
            Text('More', style: GoogleFonts.outfit(color: Colors.grey[400], fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyChallengeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Color(0xFFE8EFFF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DAILY CHALLENGE', style: GoogleFonts.outfit(color: Color(0xFF6B38FB), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                SizedBox(height: 8),
                Text('Weekly Championship', style: GoogleFonts.outfit(color: Color(0xFF1A1F36), fontWeight: FontWeight.bold, fontSize: 20)),
                SizedBox(height: 4),
                Text('Ends in 04:22:15', style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 14)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6B38FB),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text('Join Now', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      if (hex.startsWith('#')) {
        hex = hex.substring(1);
      }
      if (hex.length == 6) {
        hex = 'FF' + hex;
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Color(0xFF6B38FB);
    }
  }

  IconData _parseIcon(String name) {
    switch (name) {
      case 'science_rounded':
      case 'science':
        return Icons.science_rounded;
      case 'calculate_rounded':
      case 'calculate':
      case 'math':
        return Icons.calculate_rounded;
      case 'public_rounded':
      case 'public':
      case 'geography':
        return Icons.public_rounded;
      case 'history_edu_rounded':
      case 'history':
        return Icons.history_edu_rounded;
      case 'palette_rounded':
      case 'palette':
      case 'arts':
        return Icons.palette_rounded;
      case 'person_rounded':
        return Icons.person_rounded;
      case 'computer':
      case 'terminal':
        return Icons.terminal_rounded;
      case 'language':
      case 'translate':
        return Icons.translate_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }
}
