
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/attendance_viewmodel.dart';
import '../viewmodels/session_viewmodel.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionViewModel>().loadSessions();
    });
  }

  Future<void> _showSessionHistory(
      BuildContext context,
      int sessionId,
      String course,
      ) async {
    final records = await context
        .read<AttendanceViewModel>()
        .getAttendanceHistory(sessionId);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final present = records
            .where((item) => item['statut'] == 'présent')
            .length;

        final absent = records
            .where((item) => item['statut'] == 'absent')
            .length;

        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        course,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Présents : $present  |  Absents : $absent'),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: records.isEmpty
                      ? const Center(
                    child: Text('Aucun résultat enregistré.'),
                  )
                      : ListView.builder(
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final student = records[index];
                      final isPresent =
                          student['statut'] == 'présent';

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPresent
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            isPresent
                                ? Icons.check
                                : Icons.close,
                            color: isPresent
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        title: Text(
                          '${student['nom']} '
                              '${student['postnom']} '
                              '${student['prenom']}',
                        ),
                        subtitle: Text(
                          'Matricule : ${student['matricule']}',
                        ),
                        trailing: Text(
                          isPresent ? 'Présent' : 'Absent',
                          style: TextStyle(
                            color: isPresent
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des présences'),
      ),
      body: Consumer<SessionViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null) {
            return Center(
              child: Text(viewModel.errorMessage!),
            );
          }

          if (viewModel.sessions.isEmpty) {
            return const Center(
              child: Text('Aucune séance enregistrée.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.sessions.length,
            itemBuilder: (context, index) {
              final session = viewModel.sessions[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.history),
                  ),
                  title: Text(
                    session.cours,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Date : ${session.dateSeance}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showSessionHistory(
                      context,
                      session.id!,
                      session.cours,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}