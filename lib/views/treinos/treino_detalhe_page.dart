import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/treino.dart';

/// VIEW: detalhe de um treino.
///
/// Só exibe o treino recebido da lista (sem ViewModel, como a PerfilPage).
/// O botão "Editar" abre o formulário; se ele voltar true, esta tela devolve
/// true para a lista recarregar do Supabase.
class TreinoDetalhePage extends StatelessWidget {
  const TreinoDetalhePage({super.key, required this.treino});

  final Treino treino;

  Future<void> _editar(BuildContext context) async {
    final salvou =
        await Navigator.pushNamed(context, Rotas.treinoForm, arguments: treino);
    if (salvou == true && context.mounted) Navigator.pop(context, true);
  }

  /// dd/mm/aaaa às hh:mm no fuso do aparelho (sem pacote extra).
  static String formatarData(DateTime data) {
    final d = data.toLocal();
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} às '
        '${dois(d.hour)}:${dois(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final observacoes = treino.observacoes?.trim() ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Treino')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(treino.nome, style: tema.textTheme.headlineSmall),
            const SizedBox(height: 8),
            // Wrap quebra linha sozinho: sem overflow em tela pequena.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.fitness_center_rounded, size: 18),
                  label: Text(treino.grupoMuscular.rotulo),
                ),
                Chip(
                  avatar: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(DiaSemana.nome(treino.diaSemana)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.timer_outlined, color: cores.primary),
                    title: const Text('Duração'),
                    trailing: Text('${treino.duracaoMinutos} min',
                        style: tema.textTheme.titleMedium),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.notes_rounded, color: cores.primary),
                    title: const Text('Observações'),
                    subtitle: Text(
                        observacoes.isEmpty ? 'Nenhuma observação.' : observacoes),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading:
                        Icon(Icons.person_outline_rounded, color: cores.primary),
                    title: const Text('Cadastrado por'),
                    subtitle: Text(treino.criadoPorEmail ?? 'Não informado'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.event_rounded, color: cores.primary),
                    title: const Text('Cadastrado em'),
                    subtitle: Text(treino.criadoEm == null
                        ? 'Não informado'
                        : formatarData(treino.criadoEm!)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _editar(context),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Editar treino'),
            ),
          ],
        ),
      ),
    );
  }
}
