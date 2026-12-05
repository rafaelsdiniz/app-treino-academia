import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/views/catalogo/escolher_treino_sheet.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';

/// VIEW: detalhe de um exercício da wger, com o atalho "Adicionar a um
/// treino" (escolhe o treino e abre o formulário já com o nome).
class ExercicioDetalhePage extends StatelessWidget {
  const ExercicioDetalhePage({
    super.key,
    required this.exercicio,
    this.treinos,
  });

  final Exercicio exercicio;

  /// Sem ele (testes), o botão "Adicionar a um treino" não aparece.
  final TreinoRepository? treinos;

  Future<void> _adicionarATreino(BuildContext context) async {
    final repositorio = treinos!;
    final treino = await escolherTreino(
      context,
      repositorio: repositorio,
      exercicio: exercicio,
    );
    if (treino == null || !context.mounted) return;
    await Navigator.pushNamed(
      context,
      Rotas.exercicioDoTreinoForm,
      arguments: ExercicioDoTreino(
        treinoId: treino.id!,
        nome: exercicio.nome,
        wgerExercicioId: exercicio.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: const BarraTopo(titulo: 'Exercício'),
      bottomNavigationBar: treinos == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: () => _adicionarATreino(context),
                  icon: const Icon(CupertinoIcons.add, size: 18),
                  label: const Text('Adicionar a um treino'),
                ),
              ),
            ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _capa(),
            Text(exercicio.nome, style: tema.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: _iconeCategoria(exercicio.categoria.rotulo),
                label: Text(exercicio.categoria.rotulo),
              ),
            ),
            const SizedBox(height: 16),
            if (exercicio.imagemUrl != null) _demonstracao(context),
            _secao(
              context,
              'Descrição',
              child: Text(
                exercicio.descricao.isEmpty
                    ? 'Sem descrição disponível para este exercício.'
                    : exercicio.descricao,
              ),
            ),
            _secaoChips(context, 'Músculos', exercicio.musculos),
            _secaoChips(context, 'Equipamentos', exercicio.equipamentos),
            const SizedBox(height: 8),
            Text(
              'Dados: wger.de – CC-BY-SA',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconeCategoria(String rotulo) =>
      IconeDesenhado(Icones.doCategoriaWger(rotulo), tamanho: 18, forte: true);

  // O Hero liga essa capa à do cartão na lista do catálogo.
  Widget _capa() => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Hero(
      tag: 'exercicio-${exercicio.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          Capas.daCategoriaWger(exercicio.categoria.rotulo),
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    ),
  );

  /// Ilustração do movimento vinda da wger (nem todo exercício tem).
  Widget _demonstracao(BuildContext context) => _secao(
    context,
    'Demonstração',
    child: Image.network(
      exercicio.imagemUrl!,
      height: 200,
      width: double.infinity,
      // contain: a imagem inteira aparece, sem cortar o exercício.
      fit: BoxFit.contain,
      // A wger não manda CORS: na web, cai para uma <img> comum.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, _, _) =>
          const Text('Não foi possível carregar a demonstração.'),
      loadingBuilder: (_, filho, progresso) => progresso == null
          ? filho
          : const SizedBox(
              height: 200,
              child: Center(child: CupertinoActivityIndicator()),
            ),
    ),
  );

  Widget _secao(BuildContext context, String titulo, {required Widget child}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                child,
              ],
            ),
          ),
        ),
      );

  Widget _secaoChips(BuildContext context, String titulo, List<String> itens) =>
      itens.isEmpty
      ? const SizedBox.shrink()
      : _secao(
          context,
          titulo,
          // Wrap quebra linha sozinho: sem overflow em tela pequena.
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final item in itens) Chip(label: Text(item))],
          ),
        );
}
