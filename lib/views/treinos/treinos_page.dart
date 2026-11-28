import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/treinos_view_model.dart';
import 'package:app_treino_academia/views/treinos/filtro_treinos_sheet.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';

/// VIEW: lista de treinos do Supabase (requisitos 5 e 7).
class TreinosPage extends StatefulWidget {
  const TreinosPage({super.key, required this.repositorio});

  final TreinoRepository repositorio;

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

class _TreinosPageState extends State<TreinosPage> {
  late final TreinosViewModel _vm;
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Primeiro atribui o _vm, depois carrega: carregar() já notifica e
    // _mostrarMensagem usa o _vm.
    _vm = TreinosViewModel(widget.repositorio)..addListener(_mostrarMensagem);
    _vm.carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    _vm
      ..removeListener(_mostrarMensagem)
      ..dispose();
    super.dispose();
  }

  void _mostrarMensagem() {
    final texto = _vm.consumirMensagem();
    if (texto != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
    }
  }

  // ---------- Navegação (fica na View) ----------

  Future<void> _abrirFormulario([Treino? treino]) async {
    final salvou =
        await Navigator.pushNamed(context, Rotas.treinoForm, arguments: treino);
    if (salvou == true) await _vm.carregar();
  }

  Future<void> _abrirDetalhe(Treino treino) async {
    // O detalhe devolve true quando o treino foi editado ou excluído lá.
    final mudou = await Navigator.pushNamed(context, Rotas.treinoDetalhe,
        arguments: treino);
    if (mudou == true) await _vm.carregar();
  }

  /// Confirmação na View; a exclusão em si fica no ViewModel.
  Future<void> _confirmarExclusao(Treino treino) async {
    final confirmou = await confirmarExclusaoTreino(context, treino);
    if (confirmou) await _vm.excluir(treino);
  }

  Future<void> _abrirFiltros() async {
    final novo = await mostrarFiltroTreinos(context, _vm.filtro);
    if (novo == null) return;
    // "Limpar" no painel também apaga o texto da busca.
    if (_buscaController.text.trim() != novo.busca) {
      _buscaController.text = novo.busca;
    }
    await _vm.aplicarFiltro(novo);
  }

  Future<void> _limparFiltros() {
    _buscaController.clear();
    return _vm.limparFiltros();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Treinos'),
          actions: [
            // Badge com quantos filtros estão ligados (some quando é 0).
            ListenableBuilder(
              listenable: _vm,
              builder: (context, _) {
                final ativos = _vm.filtro.quantidadeAtivos;
                return IconButton(
                  tooltip: 'Filtrar',
                  onPressed: _abrirFiltros,
                  icon: Badge.count(
                    count: ativos,
                    isLabelVisible: ativos > 0,
                    child: const Icon(Icons.filter_list_rounded),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrirFormulario(),
          icon: const Icon(Icons.add),
          label: const Text('Novo treino'),
        ),
        body: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Column(
            children: [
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
            hintText: 'Buscar treino pelo nome',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _buscaController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _buscaController.clear();
                      _vm.aplicarFiltro(_vm.filtro.copyWith(busca: ''));
                    },
                  ),
          ),
        ),
      );

  Widget _corpo() => switch (_vm.estado) {
            EstadoTela.carregando => const EstadoCarregando(),
            EstadoTela.erro => EstadoMensagem.erro(
                detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
                aoPressionar: _vm.carregar,
              ),
            EstadoTela.vazio => _vm.filtro.vazio
                ? EstadoMensagem.vazio(
                    titulo: 'Nenhum treino cadastrado',
                    textoBotao: 'Cadastrar treino',
                    aoPressionar: () => _abrirFormulario(),
                  )
                : EstadoMensagem.vazio(
                    titulo: 'Nenhum treino com esses filtros',
                    textoBotao: 'Limpar filtros',
                    aoPressionar: _limparFiltros,
                  ),
            EstadoTela.sucesso => RefreshIndicator(
                onRefresh: _vm.carregar,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: _vm.treinos.length,
                  itemBuilder: (context, i) => _itemTreino(_vm.treinos[i]),
                ),
              ),
          };

  Widget _itemTreino(Treino treino) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final excluindo = _vm.excluindo.contains(treino.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: excluindo ? null : () => _abrirDetalhe(treino),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: cores.primaryContainer,
                  foregroundColor: cores.primary,
                  child: Text(DiaSemana.curto(treino.diaSemana),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(treino.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${treino.grupoMuscular.rotulo} • '
                        '${DiaSemana.nome(treino.diaSemana)} • '
                        '${treino.duracaoMinutos} min',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodyMedium
                            ?.copyWith(color: cores.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (excluindo)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  PopupMenuButton<_AcaoTreino>(
                    tooltip: 'Opções do treino',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (acao) => switch (acao) {
                      _AcaoTreino.editar => _abrirFormulario(treino),
                      _AcaoTreino.excluir => _confirmarExclusao(treino),
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _AcaoTreino.editar,
                        child: ListTile(
                          leading: Icon(Icons.edit_rounded),
                          title: Text('Editar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: _AcaoTreino.excluir,
                        child: ListTile(
                          leading: Icon(Icons.delete_outline_rounded),
                          title: Text('Excluir'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _AcaoTreino { editar, excluir }

/// AlertDialog "Tem certeza?" usado na lista e no detalhe do treino.
/// Devolve true só se o usuário tocar em "Excluir".
Future<bool> confirmarExclusaoTreino(BuildContext context, Treino treino) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Excluir treino?'),
      content: Text(
          'O treino "${treino.nome}" será apagado para todos os usuários. '
          'Essa ação não pode ser desfeita.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
