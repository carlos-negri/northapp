import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chamada Certa')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildHomeButton(
              context,
              icon: Icons.school,
              label: 'Meus Alunos',
              color: Colors.blueAccent,
              onPressed: () => onNavigate(2),
            ),
            const SizedBox(height: 20),
            _buildHomeButton(
              context,
              icon: Icons.class_,
              label: 'Minhas Aulas',
              color: Colors.green,
              onPressed: () => onNavigate(1),
            ),
            const SizedBox(height: 20),
            _buildHomeButton(
              context,
              icon: Icons.group,
              label: 'Minhas Turmas',
              color: Colors.deepPurple,
              onPressed: () => onNavigate(3),
            ),
          const SizedBox(height: 20),
          _buildHomeButton(
            context,
            icon: Icons.group,
            label: 'Relatório',
            color: Colors.pink,
            onPressed: () => onNavigate(4),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context,
      {required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 5,
        shadowColor: color.withOpacity(0.5),
      ),
      icon: Icon(icon, size: 28),
      label: Text(label, style: const TextStyle(fontSize: 18)),
      onPressed: onPressed,
    );
  }
}