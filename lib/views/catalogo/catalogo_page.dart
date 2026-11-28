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
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = CatalogoViewModel(widget.repositorio)..carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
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
              _campoBusca(),
              Expanded(child: _corpo()),
            ],
          ),
        ),
      );

  Widget _campoBusca() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          controller: _buscaController,
          onChanged: _vm.buscar,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Buscar exercício',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _vm.busca.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _limparBusca,
                  ),
          ),
        ),
      );

  void _limparBusca() {
    _buscaController.clear();
    _vm.limparBusca();
  }

  Widget _chipsCategorias() => SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        EstadoTela.vazio => _vm.busca.trim().isNotEmpty
            ? EstadoMensagem.vazio(
                titulo: 'Nenhum exercício encontrado',
                detalhe: 'Nada com "${_vm.busca.trim()}" nesta lista.',
                textoBotao: 'Limpar busca',
                aoPressionar: _limparBusca,
              )
            : EstadoMensagem.vazio(
                titulo: 'Nenhum exercício encontrado',
                detalhe: 'Tente outra categoria.',
                textoBotao: 'Ver todos',
                aoPressionar: () => _vm.selecionarCategoria(null),
              ),
        EstadoTela.sucesso => _lista(),
      };

  Widget _lista() {
    final itens = _vm.exerciciosVisiveis;
    // Um item extra no fim para o "Carregar mais".
    final temRodape = _vm.temMais;
    return RefreshIndicator(
      onRefresh: _vm.carregar,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: itens.length + (temRodape ? 1 : 0),
        itemBuilder: (context, i) =>
            i < itens.length ? _itemExercicio(itens[i]) : _rodape(),
      ),
    );
  }

  Widget _itemExercicio(Exercicio exercicio) {
    final detalhes = [
      exercicio.categoria.rotulo,
      ...exercicio.musculos.take(2),
    ].join(' • ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: _miniatura(exercicio),
        title: Text(exercicio.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(detalhes, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _abrirDetalhe(exercicio),
      ),
    );
  }

  // Miniatura quando a wger tem imagem; senão, um ícone.
  Widget _miniatura(Exercicio exercicio) {
    final cores = Theme.of(context).colorScheme;
    final icone = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: cores.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.fitness_center_rounded, color: cores.primary),
    );
    final url = exercicio.imagemUrl;
    if (url == null) return icone;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => icone,
        loadingBuilder: (_, filho, progresso) =>
            progresso == null ? filho : icone,
      ),
    );
  }

  Widget _rodape() => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            if (_vm.erroCarregarMais != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _vm.erroCarregarMais!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_vm.carregandoMais)
              const Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              )
            else
              OutlinedButton(
                onPressed: _vm.carregarMais,
                child: Text(_vm.erroCarregarMais == null
                    ? 'Carregar mais'
                    : 'Tentar novamente'),
              ),
          ],
        ),
      );
}
