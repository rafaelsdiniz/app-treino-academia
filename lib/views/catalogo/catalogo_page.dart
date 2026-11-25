import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/viewmodels/catalogo_view_model.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';

/// VIEW: catálogo de exercícios da API pública wger (requisito 3).
/// Trata os 4 estados: carregando, sucesso, vazio e erro.
class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key, required this.repositorio});

  final ExercicioRepository repositorio;

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  late final CatalogoViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = CatalogoViewModel(widget.repositorio)..carregar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  // A navegação fica na View (requisito 2).
  void _abrirDetalhe(Exercicio exercicio) =>
      Navigator.pushNamed(context, Rotas.exercicioDetalhe, arguments: exercicio);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Catálogo de exercícios')),
        body: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Column(
            children: [
              if (_vm.categorias.isNotEmpty) _chipsCategorias(),
              // TODO(Guilherme Valadares): campo de busca por nome aqui
              //   (TextField que chama o ViewModel; nada de lógica na View).
              Expanded(child: _corpo()),
            ],
          ),
        ),
      );

  Widget _chipsCategorias() => SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('Todos'),
                selected: _vm.categoriaSelecionada == null,
                onSelected: (_) => _vm.selecionarCategoria(null),
              ),
            ),
            for (final categoria in _vm.categorias)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(categoria.rotulo),
                  selected: _vm.categoriaSelecionada?.id == categoria.id,
                  onSelected: (_) => _vm.selecionarCategoria(categoria),
                ),
              ),
          ],
        ),
      );

  Widget _corpo() => switch (_vm.estado) {
        EstadoTela.carregando =>
          const EstadoCarregando(mensagem: 'Buscando exercícios na wger...'),
        EstadoTela.erro => EstadoMensagem.erro(
            detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
            aoPressionar: _vm.carregar,
          ),
        EstadoTela.vazio => EstadoMensagem.vazio(
            titulo: 'Nenhum exercício encontrado',
            detalhe: 'Tente outra categoria.',
            textoBotao: 'Ver todos',
            aoPressionar: () => _vm.selecionarCategoria(null),
          ),
        EstadoTela.sucesso => RefreshIndicator(
            onRefresh: _vm.carregar,
            child: ListView.separated(
              itemCount: _vm.exercicios.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final exercicio = _vm.exercicios[i];
                final detalhes = [
                  exercicio.categoria.rotulo,
                  ...exercicio.musculos.take(2),
                ].join(' • ');
                // TODO(Guilherme Valadares): mostrar exercicio.imagemUrl
                //   (Image.network com errorBuilder) quando existir.
                return ListTile(
                  leading: const CircleAvatar(
                      child: Icon(Icons.fitness_center, size: 20)),
                  title: Text(exercicio.nome,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(detalhes,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _abrirDetalhe(exercicio),
                );
              },
            ),
          ),
      };
}
