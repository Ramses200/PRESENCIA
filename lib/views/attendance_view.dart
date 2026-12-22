
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/session.dart';
import '../viewmodels/attendance_viewmodel.dart';

class AttendanceView extends StatefulWidget {
  final Session session;

  const AttendanceView({
    super.key,
    required this.session,
  });

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<AttendanceViewModel>()
          .loadAttendance(widget.session.id!);
    });
  }

  Future<void> _saveAttendance() async {
    final viewModel = context.read<AttendanceViewModel>();

    final success = await viewModel.saveAttendance(widget.session.id!);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appel enregistré avec succès !'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ?? 'Une erreur est survenue.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prise des présences'),
      ),
      body: Consumer<AttendanceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null &&
              viewModel.students.isEmpty) {
            return Center(
              child: Text(viewModel.errorMessage!),
            );
          }

          if (viewModel.students.isEmpty) {
            return const Center(
              child: Text(
                'Aucun étudiant enregistré.\n'
                    'Ajoutez des étudiants avant de faire l’appel.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return Column(
            children: [
              // Informations sur la séance.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: const Color(0xFFEAF0F8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.session.cours,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text('Date : ${widget.session.dateSeance}'),
                    const SizedBox(height: 10),
                    Text(
                      'Étudiants marqués : '
                          '${viewModel.markedCount}/${viewModel.students.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Liste des étudiants.
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: viewModel.students.length,
                  itemBuilder: (context, index) {
                    final student = viewModel.students[index];

                    final status =
                    viewModel.statuses[student.id];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${student.nom} ${student.postnom} '
                                  '${student.prenom}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Matricule : ${student.matricule}'),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      viewModel.markPresent(student.id!);
                                    },
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                    ),
                                    label: const Text('Présent'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                      status == 'présent'
                                          ? Colors.white
                                          : Colors.green,
                                      backgroundColor:
                                      status == 'présent'
                                          ? Colors.green
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      viewModel.markAbsent(student.id!);
                                    },
                                    icon: const Icon(Icons.cancel_outlined),
                                    label: const Text('Absent'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                      status == 'absent'
                                          ? Colors.white
                                          : Colors.red,
                                      backgroundColor:
                                      status == 'absent'
                                          ? Colors.red
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (status == null)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  'Statut non défini',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bouton d'enregistrement.
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: viewModel.isSaving
                          ? null
                          : _saveAttendance,
                      icon: viewModel.isSaving
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.save),
                      label: Text(
                        viewModel.isSaving
                            ? 'Enregistrement...'
                            : 'Enregistrer l’appel',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}