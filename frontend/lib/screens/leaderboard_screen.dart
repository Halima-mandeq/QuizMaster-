import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).fetchLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isLoading && auth.leaderboard.isEmpty) {
          return Center(child: CircularProgressIndicator(color: Color(0xFF6B38FB)));
        }

        final leaderboard = auth.leaderboard;
        final currentUser = auth.user;
        
        // Find current user rank
        int currentRank = -1;
        if (currentUser != null) {
          currentRank = leaderboard.indexWhere((u) => u['_id'] == currentUser['_id']);
          if (currentRank != -1) currentRank += 1; // 1-indexed
          else {
            // Mock rank if not in top 10 for demo purposes
            currentRank = 12; 
          }
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => auth.fetchLeaderboard(),
              color: Color(0xFF6B38FB),
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(24, 20, 24, 120),
                child: Column(
                  children: [
                    Text(
                      'Leaderboard',
                      style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36)),
                    ),
                    Text(
                      'Top quiz masters this week',
                      style: GoogleFonts.outfit(fontSize: 15, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 30),
                    if (leaderboard.isNotEmpty) _buildPodiumSection(leaderboard),
                    SizedBox(height: 30),
                    if (leaderboard.length > 3) _buildLeaderboardList(leaderboard.sublist(3)),
                    if (leaderboard.isEmpty) 
                      Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Text('No players yet!', style: GoogleFonts.outfit(color: Colors.grey)),
                      ),
                  ],
                ),
              ),
            ),
            if (currentUser != null) _buildStickyUserRank(currentUser, currentRank),
          ],
        );
      },
    );
  }

  Widget _buildPodiumSection(List<dynamic> leaderboard) {
    final first = leaderboard.length > 0 ? leaderboard[0] : null;
    final second = leaderboard.length > 1 ? leaderboard[1] : null;
    final third = leaderboard.length > 2 ? leaderboard[2] : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (second != null)
          _buildPodiumItem(
            second['username'] ?? 'User', 
            '${second['totalScore'] ?? 0} pts', 
            '2', 
            Color(0xFFC0C0C0), 
            120, 
            second['profileImage']?.isNotEmpty == true ? second['profileImage'] : 'https://i.pravatar.cc/150?u=${second['_id']}',
          ),
        SizedBox(width: 15),
        if (first != null)
          _buildPodiumItem(
            first['username'] ?? 'User', 
            '${first['totalScore'] ?? 0} pts', 
            '1', 
            Color(0xFFFFD700), 
            160, 
            first['profileImage']?.isNotEmpty == true ? first['profileImage'] : 'https://i.pravatar.cc/150?u=${first['_id']}', 
            isGold: true,
          ),
        SizedBox(width: 15),
        if (third != null)
          _buildPodiumItem(
            third['username'] ?? 'User', 
            '${third['totalScore'] ?? 0} pts', 
            '3', 
            Color(0xFFCD7F32), 
            100, 
            third['profileImage']?.isNotEmpty == true ? third['profileImage'] : 'https://i.pravatar.cc/150?u=${third['_id']}',
          ),
      ],
    );
  }

  Widget _buildPodiumItem(String name, String points, String rank, Color ringColor, double height, String imgUrl, {bool isGold = false}) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isGold ? 4 : 2),
              decoration: BoxDecoration(color: ringColor, shape: BoxShape.circle),
              child: CircleAvatar(
                radius: isGold ? 45 : 35, 
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Image.network(
                    imgUrl,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.person, size: isGold ? 50 : 40, color: Colors.grey),
                  ),
                ),
              ),
            ),
            if (isGold)
              Positioned(
                top: -5,
                child: Icon(Icons.stars_rounded, color: ringColor, size: 24),
              ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(isGold ? 8 : 6),
                decoration: BoxDecoration(color: ringColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                child: Text(rank, style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isGold ? 14 : 12)),
              ),
            ),
          ],
        ),
        SizedBox(height: 15),
        Container(
          width: 100,
          height: height,
          decoration: BoxDecoration(
            color: isGold ? Color(0xFF6B38FB) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 5))],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(color: isGold ? Colors.white : Color(0xFF1A1F36), fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(height: 5),
                Text(
                  points,
                  style: GoogleFonts.outfit(color: isGold ? Colors.white70 : Color(0xFF6B38FB), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardList(List<dynamic> players) {
    return Column(
      children: players.asMap().entries.map((entry) {
        final index = entry.key + 4; // Start from 4th place
        final player = entry.value;
        return _buildListItem(player, index);
      }).toList(),
    );
  }

  Widget _buildListItem(dynamic player, int rank) {
    final imgUrl = player['profileImage']?.isNotEmpty == true ? player['profileImage'] : 'https://i.pravatar.cc/150?u=${player['_id']}';
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Text('$rank', style: GoogleFonts.outfit(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(width: 20),
          CircleAvatar(
            radius: 25, 
            backgroundColor: Colors.grey[200],
            child: ClipOval(
              child: Image.network(
                imgUrl,
                errorBuilder: (context, error, stackTrace) => Icon(Icons.person, color: Colors.grey),
              ),
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player['username'] ?? 'User', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1F36))),
                Text('LEVEL ${player['level'] ?? 1}', style: GoogleFonts.outfit(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${player['totalScore'] ?? 0}', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1F36))),
              Text('PTS', style: GoogleFonts.outfit(fontSize: 10, color: Color(0xFF6B38FB), fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickyUserRank(Map<String, dynamic> currentUser, int rank) {
    final imgUrl = currentUser['profileImage']?.isNotEmpty == true ? currentUser['profileImage'] : 'https://i.pravatar.cc/150?u=You';

    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF64B5F6), Color(0xFF42A5F5)]),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Color(0xFF42A5F5).withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8))],
        ),
        child: Row(
          children: [
            Text('$rank', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
            SizedBox(width: 20),
            Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              child: CircleAvatar(
                radius: 25, 
                backgroundColor: Colors.white24,
                child: ClipOval(
                  child: Image.network(
                    imgUrl,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.person, color: Colors.white),
                  ),
                ),
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('You (${currentUser['username'] ?? 'User'})', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('YOUR CURRENT RANK', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${currentUser['totalScore'] ?? 0}', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('PTS', style: GoogleFonts.outfit(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
