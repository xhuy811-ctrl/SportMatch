import 'package:flutter/material.dart';

class RankingPage extends StatefulWidget {
  final String uid;

  const RankingPage({super.key, required this.uid});

  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {
  static const _sports = ['Tất cả', 'Cầu lông', 'Tennis', 'Bóng đá'];

  static const _players = [
    _Player(
      name: 'Nguyễn Xuân Huy',
      sport: 'Cầu lông',
      points: 2890,
    ),
    _Player(
      name: 'Nguyễn Đăng Phúc',
      sport: 'Cầu lông',
      points: 2760,
    ),
    _Player(
      name: 'Nguyễn Văn Dương',
      sport: 'Cầu lông',
      points: 1,
    ),
  ];

  String _selectedSport = 'Tất cả';

  List<_Player> get _filteredPlayers {
    if (_selectedSport == 'Tất cả') return _players;
    return _players.where((player) => player.sport == _selectedSport).toList();
  }

  @override
  Widget build(BuildContext context) {
    final players = _filteredPlayers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng xếp hạng'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _sports.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final sport = _sports[index];
                return ChoiceChip(
                  label: Text(sport),
                  selected: sport == _selectedSport,
                  onSelected: (_) => setState(() => _selectedSport = sport),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            players.length,
            (index) => _buildPlayerRow(index + 1, players[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow(int rank, _Player player) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Text(
          '#$rank',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        title: Text(player.name),
        subtitle: Text(player.sport),
        trailing: Text(
          '${player.points} điểm',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _Player {
  final String name;
  final String sport;
  final int points;

  const _Player({
    required this.name,
    required this.sport,
    required this.points,
  });
}