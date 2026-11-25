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

  Future<void> _abrirDetalhe(Treino treino) =>
      Navigator.pushNamed(context, Rotas.treinoDetalhe, arguments: treino);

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
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: _vm.treinos.length,
                  itemBuilder: (context, i) => _itemTreino(_vm.treinos[i]),
                ),
              ),
          },
        ),
      );

  // TODO(Pedro Lucas): transformar em Card com grupo muscular, dia e duração;
  //   botão/menu "Editar" (_abrirFormulario(treino)) e "Excluir" com
  //   AlertDialog de confirmação antes de chamar _vm.excluir(treino).
  //   Critério de pronto: editar e excluir funcionando e a lista atualizando.
  Widget _itemTreino(Treino treino) => ListTile(
        title: Text(treino.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
            '${treino.grupoMuscular.rotulo} • ${DiaSemana.nome(treino.diaSemana)}'),
        onTap: () => _abrirDetalhe(treino),
      );
}
