import 'package:chamada/service/turma_service.dart';
import 'package:flutter/material.dart';
import '../models/aluno.dart';
import '../models/turma.dart';
import '../service/aluno_service.dart';

class EditStudentPage extends StatefulWidget {
  final Aluno aluno;
  const EditStudentPage({super.key, required this.aluno});

  @override
  _EditStudentPageState createState() => _EditStudentPageState();
}

class _EditStudentPageState extends State<EditStudentPage> {
  final GroupService _groupService = GroupService();
  late Future<List<Group>> _groupsFuture;
  Group? _selectedGroup;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final AlunoService _alunoService = AlunoService();

  @override
  void initState() {
    super.initState();

    _groupsFuture = _groupService.getGroups().then((groups) {
      setState(() {
        if (groups.isNotEmpty) {
          _selectedGroup = groups.firstWhere(
                (g) => g.id_turma == widget.aluno.id_turma,
            orElse: () => groups.first,
          );
        } else {
          _selectedGroup = null;
        }
      });
      return groups;
    });

    _nameController.text = widget.aluno.nome;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar aluno')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: FutureBuilder<List<Group>>(
            future: _groupsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Erro: ${snapshot.error}'));
              }

              final groups = snapshot.data ?? [];

              return ListView(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nome do Aluno'),
                    validator: (value) => value!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Group>(
                    value: _selectedGroup,
                    items: groups.map((Group group) {
                      return DropdownMenuItem<Group>(
                        value: group,
                        child: Text(group.nomeTurma),
                      );
                    }).toList(),
                    onChanged: (Group? newValue) {
                      setState(() {
                        _selectedGroup = newValue;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Turma',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value == null ? 'De que turma o aluno faz parte?' : null,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveStudent,
                    child: const Text('Salvar'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _saveStudent() async {
    if (_formKey.currentState!.validate() && _selectedGroup != null) {
      try {
        final student = Aluno(
          id_aluno: widget.aluno.id_aluno,
          nome: _nameController.text,
          id_turma: _selectedGroup!.id_turma,
          nomeTurma: _selectedGroup!.nomeTurma,
        );

        final updated = await _alunoService.updateAluno(student);
        print('Aluno atualizado: $updated linhas');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aluno atualizado com sucesso!')),
        );

        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao atualizar: $e')),
        );
      }
    }
  }
}
