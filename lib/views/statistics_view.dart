
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/attendance_viewmodel.dart';

class StatisticsView extends StatefulWidget {
  const StatisticsView({super.key});

  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<StatisticsView> {
  late Future<List<Map<String, dynamic>>> _statisticsFuture;

  @override
  void initState() {
    super.initState();
    _statisticsFuture = context
        .read<AttendanceViewModel>()
        .getStudentStatistics();
  }

  Future<void> _refreshStatistics() async {
    setState(() {
      _statisticsFuture = context
          .read<AttendanceViewModel>()
          .getStudentStatistics();
    });

    await _statisticsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'Statistiques',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _refreshStatistics,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _statisticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Impossible de charger les statistiques.'),
            );
          }

          final statistics = snapshot.data ?? [];

          if (statistics.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Aucune statistique disponible.\n'
                      'Ajoutez des étudiants et enregistrez des appels.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          final moyenne = statistics.fold<double>(
            0,
                (sum, item) =>
            sum + (item['taux_presence'] as num).toDouble(),
          ) /
              statistics.length;

          return RefreshIndicator(
            onRefresh: _refreshStatistics,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF142B4A),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Taux moyen de présence',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${moyenne.toStringAsFixed(1)} %',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${statistics.length} étudiant(s) enregistré(s)',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Statistiques individuelles',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF142B4A),
                  ),
                ),
                const SizedBox(height: 12),
                ...statistics.map((student) {
                  final nom =
                      '${student['nom']} ${student['postnom']} '
                      '${student['prenom']}';

                  final taux =
                  (student['taux_presence'] as num).toDouble();

                  final presences = student['presences'] as int;
                  final absences = student['absences'] as int;
                  final total = student['total_seances'] as int;

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 13),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nom,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Matricule : ${student['matricule']}',
                            style: const TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Taux de présence'),
                              Text(
                                '${taux.toStringAsFixed(1)} %',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF168A79),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (taux / 100).clamp(0.0, 1.0),
                              minHeight: 9,
                              backgroundColor: Colors.black12,
                              valueColor:
                              const AlwaysStoppedAnimation<Color>(
                                Color(0xFF168A79),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              _statItem('Présences', presences, Colors.green),
                              _statItem('Absences', absences, Colors.red),
                              _statItem('Séances', total, Colors.blue),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}