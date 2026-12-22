
import 'package:flutter/material.dart';

import 'students_view.dart';
import 'sessions_view.dart';
import 'history_view.dart';
import 'statistics_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  static const Color bleuNuit = Color(0xFF142B4A);
  static const Color bleuClair = Color(0xFFE8F0FC);
  static const Color fond = Color(0xFFF4F7FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        title: const Text(
          'Présencia',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(
              Icons.account_circle_outlined,
              size: 30,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de bienvenue
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: bleuNuit,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 35,
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Bienvenue sur Présencia',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Gérez facilement les présences de vos étudiants.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Tableau de bord',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: bleuNuit,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Accédez aux différentes fonctionnalités.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 18),

            // Étudiants
            _menuCard(
              icon: Icons.people_alt_outlined,
              title: 'Étudiants',
              description: 'Gérer la liste des étudiants',
              color: const Color(0xFF2878D0),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StudentsView(),
                  ),
                );
              },
            ),

            // Séances
            _menuCard(
              icon: Icons.calendar_month_outlined,
              title: 'Séances',
              description: 'Créer et consulter les séances',
              color: const Color(0xFF168A79),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SessionsView(),
                  ),
                );
              },
            ),

            // Appel
            _menuCard(
              icon: Icons.fact_check_outlined,
              title: 'Appel',
              description: 'Enregistrer les présences',
              color: const Color(0xFFE69A32),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SessionsView(),
                  ),
                );
              },
            ),

            // Historique
            _menuCard(
              icon: Icons.history,
              title: 'Historique',
              description: 'Consulter les anciens appels',
              color: const Color(0xFF6A9A32),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryView(),
                  ),
                );
              },
            ),

            // Statistiques
            _menuCard(
              icon: Icons.bar_chart_outlined,
              title: 'Statistiques',
              description: 'Consulter les taux de présence',
              color: const Color(0xFF8062C5),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StatisticsView(),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Présencia • Gestion intelligente des présences',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Construction des cartes du tableau de bord
  Widget _menuCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 27,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: bleuNuit,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              description,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.black38,
          ),
        ),
      ),
    );
  }
}