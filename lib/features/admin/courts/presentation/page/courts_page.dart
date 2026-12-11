import 'package:flutter/material.dart';

class CourtsPage extends StatefulWidget {
  final String uid;

  const CourtsPage({super.key, required this.uid});

  @override
  State<CourtsPage> createState() => _CourtsPageState();
}

class _CourtsPageState extends State<CourtsPage> {
  static const _sports = ['Tất cả', 'Cầu lông', 'Tennis', 'Bóng đá'];

  static const _courts = [
    _Court(
      name: 'Sân cầu lông Đại Yên',
      location: 'Đại Yên, Hà Nội',
      sport: 'Cầu lông',
      price: '40.000đ/giờ',
      icon: Icons.sports_tennis,
    ),
    _Court(
      name: 'SportHub Tennis Club',
      location: 'Quận 1, TP.HCM',
      sport: 'Tennis',
      price: '180.000đ/giờ',
      icon: Icons.sports_tennis,
    ),
    _Court(
      name: 'Sân bóng đá Mini Victory',
      location: 'Bình Thạnh, TP.HCM',
      sport: 'Bóng đá',
      price: '350.000đ/giờ',
      icon: Icons.sports_soccer,
    ),
  ];

  String _selectedSport = 'Tất cả';
  String _query = '';

  List<_Court> get _filteredCourts => _courts.where((court) {
        final matchesSport =
            _selectedSport == 'Tất cả' || court.sport == _selectedSport;
        final matchesQuery = _query.isEmpty ||
            court.name.toLowerCase().contains(_query.toLowerCase()) ||
            court.location.toLowerCase().contains(_query.toLowerCase());
        return matchesSport && matchesQuery;
      }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sân thể thao'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: const InputDecoration(
              hintText: 'Tìm sân hoặc khu vực...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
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
          ..._filteredCourts.map(_buildCourtCard),
        ],
      ),
    );
  }

  Widget _buildCourtCard(_Court court) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(court.icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    court.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(court.location),
                  const SizedBox(height: 4),
                  Text(
                    court.price,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: () {},
              child: const Text('Đặt sân'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Court {
  final String name;
  final String location;
  final String sport;
  final String price;
  final IconData icon;

  const _Court({
    required this.name,
    required this.location,
    required this.sport,
    required this.price,
    required this.icon,
  });
}