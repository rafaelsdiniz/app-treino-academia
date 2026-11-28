import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/exercicio.dart';

/// VIEW: detalhe de um exercício da wger.
class ExercicioDetalhePage extends StatelessWidget {
  const ExercicioDetalhePage({super.key, required this.exercicio});

  final Exercicio exercicio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercício'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _imagem(context),
            Text(exercicio.nome, style: tema.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: const Icon(Icons.category_rounded, size: 18),
                label: Text(exercicio.categoria.rotulo),
              ),
            ),
            const SizedBox(height: 16),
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
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagem(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final vazia = Container(
      height: 200,
      alignment: Alignment.center,
      color: cores.primaryContainer,
      child: Icon(Icons.fitness_center_rounded, size: 64, color: cores.primary),
    );
    final url = exercicio.imagemUrl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: url == null
            ? vazia
            : Image.network(
                url,
                height: 200,
                width: double.infinity,
                // contain: a imagem inteira aparece, sem cortar o exercício.
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => vazia,
                loadingBuilder: (_, filho, progresso) => progresso == null
                    ? filho
                    : SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: progresso.expectedTotalBytes == null
                                ? null
                                : progresso.cumulativeBytesLoaded /
                                    progresso.expectedTotalBytes!,
                          ),
                        ),
                      ),
              ),
      ),
    );
  }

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
