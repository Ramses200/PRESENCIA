
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../viewmodels/student_viewmodel.dart';

class StudentsView extends StatefulWidget {
  const StudentsView({super.key});

  @override
  State<StudentsView> createState() => _StudentsViewState();
}

class _StudentsViewState extends State<StudentsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<StudentViewModel>().loadStudents();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showStudentForm({Student? student}) async {
    final viewModel = context.read<StudentViewModel>();

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _StudentFormDialog(
        student: student,
        viewModel: viewModel,
      ),
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            student == null
                ? 'Étudiant enregistré avec succès.'
                : 'Informations modifiées avec succès.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _confirmDelete(Student student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet étudiant ?'),
        content: Text(
          'Voulez-vous vraiment supprimer ${student.nom} ${student.prenom} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || student.id == null || !mounted) return;

    final viewModel = context.read<StudentViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      await viewModel.deleteStudent(student.id!);

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Étudiant supprimé avec succès.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text('Erreur de suppression : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestion des étudiants',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<StudentViewModel>(
        builder: (context, viewModel, child) {
          final query = _searchController.text.toLowerCase();

          final filteredStudents = viewModel.students.where((student) {
            final fullName =
            '${student.nom} ${student.postnom} ${student.prenom}'
                .toLowerCase();

            return fullName.contains(query) ||
                student.matricule.toLowerCase().contains(query);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un étudiant...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      'Liste des étudiants',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text('${viewModel.students.length} étudiant(s)'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: viewModel.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : viewModel.errorMessage != null
                    ? Center(child: Text(viewModel.errorMessage!))
                    : filteredStudents.isEmpty
                    ? const Center(
                  child: Text('Aucun étudiant enregistré.'),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = filteredStudents[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                          const Color(0xFFE8F0FC),
                          child: Text(
                            student.nom.isNotEmpty
                                ? student.nom[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Color(0xFF142B4A),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          '${student.nom} ${student.postnom} ${student.prenom}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Matricule : ${student.matricule}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Modifier',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  _showStudentForm(
                                    student: student,
                                  ),
                            ),
                            IconButton(
                              tooltip: 'Supprimer',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _confirmDelete(student),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStudentForm(),
        backgroundColor: const Color(0xFF142B4A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Ajouter'),
      ),
    );
  }
}

class _StudentFormDialog extends StatefulWidget {
  final Student? student;
  final StudentViewModel viewModel;

  const _StudentFormDialog({
    required this.student,
    required this.viewModel,
  });

  @override
  State<_StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<_StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _matriculeController;
  late final TextEditingController _nomController;
  late final TextEditingController _postnomController;
  late final TextEditingController _prenomController;

  bool _isSaving = false;

  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();

    _matriculeController = TextEditingController(
      text: widget.student?.matricule ?? '',
    );
    _nomController = TextEditingController(
      text: widget.student?.nom ?? '',
    );
    _postnomController = TextEditingController(
      text: widget.student?.postnom ?? '',
    );
    _prenomController = TextEditingController(
      text: widget.student?.prenom ?? '',
    );
  }

  @override
  void dispose() {
    _matriculeController.dispose();
    _nomController.dispose();
    _postnomController.dispose();
    _prenomController.dispose();
    super.dispose();
  }

  Widget _formField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ce champ est obligatoire.';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);

    final student = Student(
      id: widget.student?.id,
      matricule: _matriculeController.text.trim(),
      nom: _nomController.text.trim(),
      postnom: _postnomController.text.trim(),
      prenom: _prenomController.text.trim(),
      dateInscription:
      widget.student?.dateInscription ??
          DateTime.now().toIso8601String(),
    );

    try {
      if (_isEditing) {
        await widget.viewModel.updateStudent(student);
      } else {
        await widget.viewModel.addStudent(student);
      }

      if (!mounted) return;

      if (widget.viewModel.errorMessage != null) {
        throw Exception(widget.viewModel.errorMessage);
      }

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur : vérifiez les informations. '
                'Le matricule existe peut-être déjà. ($e)',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Modifier l’étudiant' : 'Nouvel étudiant',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _formField(_matriculeController, 'Matricule'),
              _formField(_nomController, 'Nom'),
              _formField(_postnomController, 'Postnom'),
              _formField(_prenomController, 'Prénom'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop(false);
          },
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveStudent,
          child: _isSaving
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : Text(_isEditing ? 'Enregistrer' : 'Ajouter'),
        ),
      ],
    );
  }
}