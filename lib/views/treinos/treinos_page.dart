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

  @override
  void initState() {
    super.initState();
    _vm = TreinosViewModel(widget.repositorio)
      ..addListener(_mostrarMensagem)
      ..carregar();
  }

  @override
  void dispose() {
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
    if (novo != null) await _vm.aplicarFiltro(novo);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Treinos'),
          actions: [
            // TODO(João Vitor Araújo): Badge com a quantidade de filtros ativos.
            IconButton(
              tooltip: 'Filtrar',
              icon: const Icon(Icons.filter_list),
              onPressed: _abrirFiltros,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrirFormulario(),
          icon: const Icon(Icons.add),
          label: const Text('Novo treino'),
        ),
        body: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => switch (_vm.estado) {
            EstadoTela.carregando => const EstadoCarregando(),
            EstadoTela.erro => EstadoMensagem.erro(
                detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
                aoPressionar: _vm.carregar,
              ),
            EstadoTela.vazio => EstadoMensagem.vazio(
                titulo: _vm.filtro.vazio
                    ? 'Nenhum treino cadastrado'
                    : 'Nenhum treino com esses filtros',
                textoBotao: 'Cadastrar treino',
                aoPressionar: () => _abrirFormulario(),
              ),
            EstadoTela.sucesso => RefreshIndicator(
                onRefresh: _vm.carregar,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: _vm.treinos.length,
                  itemBuilder: (context, i) => _itemTreino(_vm.treinos[i]),
                ),
              ),
          },
        ),
      );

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
