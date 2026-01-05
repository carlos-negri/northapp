import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para copiar para a área de transferência
import '../service/report_service.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final ReportService _reportService = ReportService();
  late Future<List<Map<String, dynamic>>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = _reportService.getReportsComTurma();
  }

  // Função para gerar o texto formatado
  String _formatReportText(Map<String, List<Map<String, dynamic>>> grouped) {
    final buffer = StringBuffer();

    final sortedDates = grouped.keys.toList()
      ..sort((a, b) {
        try {
          final aParts = a.split('/');
          final bParts = b.split('/');
          final aDate = DateTime(
              int.parse(aParts[2]), int.parse(aParts[1]), int.parse(aParts[0]));
          final bDate = DateTime(
              int.parse(bParts[2]), int.parse(bParts[1]), int.parse(bParts[0]));
          return aDate.compareTo(bDate);
        } catch (_) {
          return a.compareTo(b);
        }
      });

    for (final date in sortedDates) {
      buffer.writeln(date);
      for (final r in grouped[date]!) {
        buffer.writeln('• ${r['nomeTurma']} - ${r['horaInicio']} - ${r['horaFim']}');
      }
      buffer.writeln();
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório de Aulas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Limpar relatórios',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Confirmar limpeza'),
                  content: const Text('Deseja apagar todos os relatórios?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Apagar'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await _reportService.clearReports();
                setState(() {
                  _loadReports();
                });
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Relatórios apagados com sucesso')),
                );
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum relatório salvo.'));
          }

          final reports = snapshot.data!;

          // Agrupar relatórios por data
          final Map<String, List<Map<String, dynamic>>> groupedByDate = {};

          for (var r in reports) {
            final date = r['data'] ?? 'Data indefinida';
            groupedByDate.putIfAbsent(date, () => []).add(r);
          }

          // Ordenar as datas
          final sortedDates = groupedByDate.keys.toList()
            ..sort((a, b) {
              try {
                final aParts = a.split('/');
                final bParts = b.split('/');
                final aDate = DateTime(
                    int.parse(aParts[2]), int.parse(aParts[1]), int.parse(aParts[0]));
                final bDate = DateTime(
                    int.parse(bParts[2]), int.parse(bParts[1]), int.parse(bParts[0]));
                return aDate.compareTo(bDate);
              } catch (_) {
                return a.compareTo(b); // fallback
              }
            });

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _loadReports();
              });
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 80),
              children: sortedDates.map((date) {
                final lessons = groupedByDate[date]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Text(
                        date,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...lessons.map((r) => ListTile(
                      title: Text(
                          '${r['nomeTurma']} - ${r['horaInicio']} - ${r['horaFim']}'),
                    )),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
      floatingActionButton: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();

          final reports = snapshot.data!;
          final groupedByDate = <String, List<Map<String, dynamic>>>{};
          for (var r in reports) {
            final date = r['data'] ?? 'Data indefinida';
            groupedByDate.putIfAbsent(date, () => []).add(r);
          }

          return FloatingActionButton.extended(
            onPressed: () async {
              final texto = _formatReportText(groupedByDate);
              await Clipboard.setData(ClipboardData(text: texto));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Relatório copiado para a área de transferência')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar relatório'),
          );
        },
      ),
    );
  }
}
