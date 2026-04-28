import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuizResultScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final dynamic rawArgs = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> args = rawArgs is Map<String, dynamic> ? rawArgs : {
      'score': 8,
      'total': 10,
    };
    
    final int score = args['score'] ?? 0;
    final int total = args['total'] ?? 10;
    // For demo purposes, we'll calculate wrong/skipped based on score
    final int correct = score;
    final int wrong = total - score;
    final int skipped = 0;

    return Scaffold(
      body: Stack(
        children: [
          // Purple Gradient Background
          Container(
            height: MediaQuery.of(context).size.height * 0.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF6B38FB), Color(0xFF8B5AEE)],
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Custom App Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.chevron_left_rounded, color: Colors.white, size: 30),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Result',
                          style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 48), // Spacer for centering
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Trophy and Well Done
                  _buildTrophySection(),
                  
                  SizedBox(height: 20),
                  
                  Text('Well Done!', style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 8),
                  Text('You have completed the quiz.', style: GoogleFonts.outfit(fontSize: 16, color: Colors.white.withOpacity(0.9))),
                  
                  SizedBox(height: 40),
                  
                  // Result Card
                  _buildResultCard(context, correct, total, wrong, skipped),
                  
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrophySection() {
    return Container(
      height: 180,
      width: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Confetti-like background (mocked with icons)
          ...List.generate(12, (index) {
            final double angle = (index * 30) * 0.0174533;
            return Transform.translate(
              offset: Offset(70 * (index % 2 == 0 ? 1 : 0.8) * (index < 6 ? 1 : -1), 60 * (index % 3 == 0 ? 1 : -1)),
              child: Icon(
                index % 3 == 0 ? Icons.square : (index % 2 == 0 ? Icons.circle : Icons.change_history),
                color: [Colors.yellow, Colors.blue, Colors.pink, Colors.green][index % 4].withOpacity(0.6),
                size: 8,
              ),
            );
          }),
          // Trophy
          Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 100),
          Positioned(
            top: 45,
            child: Icon(Icons.star, color: Colors.white.withOpacity(0.5), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, int correct, int total, int wrong, int skipped) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24),
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Score', style: GoogleFonts.outfit(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600)),
          SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(text: '$correct', style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF00C853))),
                TextSpan(text: ' / $total', style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
          
          Text(
            '+${correct * 100} POINTS',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B38FB),
              letterSpacing: 1.2,
            ),
          ),
          
          SizedBox(height: 32),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatColumn('Correct', '$correct', Color(0xFF00C853)),
              _buildStatColumn('Wrong', '$wrong', Color(0xFFD50000)),
              _buildStatColumn('Skipped', '$skipped', Colors.black),
            ],
          ),
          
          SizedBox(height: 40),
          
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6B38FB),
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 60),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            child: Text('Review Answers', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          
          SizedBox(height: 12),
          
          OutlinedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[400],
              side: BorderSide(color: Colors.grey[200]!, width: 1),
              minimumSize: Size(double.infinity, 60),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text('Back to Home', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[700])),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.outfit(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        Text(value, style: GoogleFonts.outfit(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
