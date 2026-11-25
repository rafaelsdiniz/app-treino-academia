import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/treino.dart';

/// VIEW: detalhe de um treino.
///
/// TODO(João Vitor Araújo): completar a tela:
///   - cabeçalho com nome, grupo muscular (Chip) e dia da semana;
///   - duração, observações, "Cadastrado por" (criadoPorEmail) e data;
///   - botão "Editar" que abre Rotas.treinoForm com o treino e, se voltar
///     true, faz Navigator.pop(context, true) para a lista recarregar;
///   - (opcional) lista de exercícios do treino (tabela exercicios_do_treino).
class TreinoDetalhePage extends StatelessWidget {
  const TreinoDetalhePage({super.key, required this.treino});

  final Treino treino;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detalhe do treino')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(treino.nome, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(treino.grupoMuscular.rotulo),
            Text(DiaSemana.nome(treino.diaSemana)),
            Text('${treino.duracaoMinutos} min'),
            const SizedBox(height: 16),
            const Text('Tela em construção (João Vitor).'),
          ],
        ),
      );
}
