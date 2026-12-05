import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/treinos_view_model.dart';
import 'package:app_treino_academia/views/treinos/filtro_treinos_sheet.dart';
import 'package:app_treino_academia/views/widgets/confirmacao.dart';
import 'package:app_treino_academia/views/widgets/entrada_animada.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: os treinos da semana do usuário, agrupados por dia, com busca e
/// filtros aplicados na consulta ao Supabase (requisitos 5 e 7).
class TreinosPage extends StatefulWidget {
  const TreinosPage({super.key, required this.repositorio, this.ativa = true});

  final TreinoRepository repositorio;

  /// true quando a aba está visível; ao voltar para ela, recarrega.
  final bool ativa;

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

enum _AcaoTreino { editar, excluir }

/// Confirmação de exclusão usada na lista e no detalhe do treino.
Future<bool> confirmarExclusaoTreino(BuildContext context, Treino treino) =>
    confirmar(
      context,
      titulo: 'Excluir treino?',
      mensagem:
          'O treino "${treino.nome}" e os exercícios dele serão '
          'apagados. Essa ação não pode ser desfeita.',
      acao: 'Excluir',
    );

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
  void didUpdateWidget(TreinosPage antigo) {
    super.didUpdateWidget(antigo);
    if (widget.ativa && !antigo.ativa) _vm.carregar();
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

  /// [argumento]: o Treino a editar, o dia (int) de um treino novo ou nada.
  Future<void> _abrirFormulario([Object? argumento]) async {
    final salvou = await Navigator.pushNamed(
      context,
      Rotas.treinoForm,
      arguments: argumento,
    );
    if (salvou == true) await _vm.carregar();
  }

  /// O detalhe pode editar o treino e os exercícios: sempre recarrega.
  Future<void> _abrirDetalhe(Treino treino) async {
    await Navigator.pushNamed(context, Rotas.treinoDetalhe, arguments: treino);
    await _vm.carregar();
  }

  /// Abre as ações do treino (editar/excluir) num Action Sheet, estilo iOS.
  Future<void> _abrirAcoes(Treino treino) async {
    final acao = await showCupertinoModalPopup<_AcaoTreino>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(treino.nome),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, _AcaoTreino.editar),
            child: const Text('Editar'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, _AcaoTreino.excluir),
            child: const Text('Excluir'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ),
    );
    if (!mounted || acao == null) return;
    switch (acao) {
      case _AcaoTreino.editar:
        await _abrirFormulario(treino);
      case _AcaoTreino.excluir:
        await _confirmarExclusao(treino);
    }
  }

  /// Confirmação na View; a exclusão em si fica no ViewModel.
  Future<void> _confirmarExclusao(Treino treino) async {
    final confirmou = await confirmarExclusaoTreino(context, treino);
    if (confirmou) await _vm.excluir(treino);
  }

  /// Usado pelo swipe-to-delete: sempre devolve false para o Dismissible
  /// voltar à posição original (o item só some quando o ViewModel
  /// atualizar a lista, depois da exclusão confirmada no Supabase).
  Future<bool> _confirmarExclusaoViaSwipe(Treino treino) async {
    await _confirmarExclusao(treino);
    return false;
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

  void _limparBusca() {
    _buscaController.clear();
    _vm.aplicarFiltro(_vm.filtro.copyWith(busca: ''));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => CustomScrollView(
        // Bouncing em todas as plataformas: sem ela o "puxar para
        // atualizar" do Cupertino não dispara no Android nem na web.
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('TREINOS'),
            actions: [_botaoFiltro(), _botaoNovo(), const SizedBox(width: 8)],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: CupertinoSearchTextField(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerLowest,
                  controller: _buscaController,
                  placeholder: 'Buscar treino pelo nome',
                  onChanged: _vm.buscar,
                  onSuffixTap: _limparBusca,
                ),
              ),
            ),
          ),
          CupertinoSliverRefreshControl(onRefresh: _vm.carregar),
          ..._corpo(),
        ],
      ),
    ),
  );

  Widget _botaoFiltro() {
    final ativos = _vm.filtro.quantidadeAtivos;
    return Tooltip(
      message: 'Filtrar',
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: _abrirFiltros,
        child: Badge.count(
          count: ativos,
          isLabelVisible: ativos > 0,
          child: Icon(
            CupertinoIcons.slider_horizontal_3,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _botaoNovo() => Tooltip(
    message: 'Novo treino',
    child: CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => _abrirFormulario(),
      child: const Icon(CupertinoIcons.add_circled_solid, size: 28),
    ),
  );

  List<Widget> _corpo() => switch (_vm.estado) {
    EstadoTela.carregando => const [
      SliverFillRemaining(hasScrollBody: false, child: EstadoCarregando()),
    ],
    EstadoTela.erro => [
      SliverFillRemaining(
        hasScrollBody: false,
        child: EstadoMensagem.erro(
          detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
          aoPressionar: _vm.carregar,
        ),
      ),
    ],
    EstadoTela.vazio when _vm.filtro.vazio => [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, Tema.espacoBarraInferior),
        sliver: SliverList.list(children: _semanaLivre()),
      ),
    ],
    EstadoTela.vazio => [
      SliverFillRemaining(
        hasScrollBody: false,
        child: EstadoMensagem.vazio(
          titulo: 'Nenhum treino com esses filtros',
          textoBotao: 'Limpar filtros',
          aoPressionar: _limparFiltros,
        ),
      ),
    ],
    EstadoTela.sucesso => [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, Tema.espacoBarraInferior),
        sliver: SliverList.list(children: _porDia()),
      ),
    ],
  };

  /// Conta sem treinos: convite para o plano sugerido e os 7 dias com um
  /// espaço "Adicionar treino" em cada (já abre o formulário no dia).
  List<Widget> _semanaLivre() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return [
      Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cores.primaryContainer,
              cores.primaryContainer.withValues(alpha: 0.4),
            ],
          ),
          borderRadius: Tema.raioDestaque,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sua semana está livre', style: tema.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Comece com um plano pronto de segunda a sexta, com exercícios, '
              'séries e cargas, ou toque num dia para criar o seu.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: cores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _vm.montandoPlano ? null : _vm.usarPlanoSugerido,
              icon: _vm.montandoPlano
                  ? const CupertinoActivityIndicator(color: Colors.white)
                  : const Icon(CupertinoIcons.sparkles, size: 18),
              label: const Text('Usar plano sugerido'),
            ),
          ],
        ),
      ),
      for (var dia = 1; dia <= 7; dia++) ...[
        _tituloDia(dia, 0),
        EntradaAnimada(indice: dia - 1, child: _diaLivre(dia)),
      ],
    ];
  }

  Widget _diaLivre(int dia) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Semantics(
      button: true,
      label: 'Adicionar treino na ${DiaSemana.nome(dia)}',
      excludeSemantics: true,
      child: ToqueEscala(
        aoTocar: () => _abrirFormulario(dia),
        child: CustomPaint(
          painter: _BordaTracejada(cor: cores.outline.withValues(alpha: 0.5)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: cores.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    CupertinoIcons.add,
                    size: 18,
                    color: cores.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dia >= 6
                        ? 'Descanso ou um treino leve?'
                        : 'Adicionar treino',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: cores.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Um título por dia da semana e os treinos daquele dia embaixo
  /// (a consulta já vem ordenada por dia_semana).
  List<Widget> _porDia() {
    final itens = <Widget>[];
    var indice = 0;
    for (var dia = 1; dia <= 7; dia++) {
      final doDia = _vm.treinos.where((t) => t.diaSemana == dia).toList();
      if (doDia.isEmpty) continue;
      itens
        ..add(_tituloDia(dia, doDia.length))
        ..addAll([
          for (final treino in doDia)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EntradaAnimada(
                indice: indice++,
                child: _itemTreino(treino),
              ),
            ),
        ]);
    }
    return itens;
  }

  Widget _tituloDia(int dia, int quantidade) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final ehHoje = dia == DateTime.now().weekday;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Text(
              DiaSemana.nome(dia).toUpperCase(),
              style: tema.textTheme.labelMedium?.copyWith(
                color: ehHoje ? cores.primary : cores.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            if (ehHoje) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: cores.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'HOJE',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: cores.onPrimary,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
            const Spacer(),
            if (quantidade > 1)
              Text(
                '$quantidade treinos',
                style: Tema.numeros(cores.onSurfaceVariant, tamanho: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _itemTreino(Treino treino) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final excluindo = _vm.excluindo.contains(treino.id);
    final qtd = treino.quantidadeExercicios;
    return Dismissible(
      key: ValueKey(treino.id),
      direction: excluindo
          ? DismissDirection.none
          : DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmarExclusaoViaSwipe(treino),
      background: _fundoSwipeExcluir(cores),
      child: ToqueEscala(
        aoTocar: excluindo ? null : () => _abrirDetalhe(treino),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
          decoration: Tema.cartao(cores),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  Capas.doGrupoMuscular(treino.grupoMuscular),
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      treino.grupoMuscular.rotulo.toUpperCase(),
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: cores.primary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      treino.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.timer,
                          size: 14,
                          color: cores.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${treino.duracaoMinutos} min',
                          style: Tema.numeros(
                            cores.onSurfaceVariant,
                            tamanho: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          CupertinoIcons.list_bullet,
                          size: 14,
                          color: cores.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$qtd ${qtd == 1 ? 'exercício' : 'exercícios'}',
                            overflow: TextOverflow.ellipsis,
                            style: Tema.numeros(
                              cores.onSurfaceVariant,
                              tamanho: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (excluindo)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: CupertinoActivityIndicator(),
                )
              else
                Tooltip(
                  message: 'Opções do treino',
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _abrirAcoes(treino),
                    child: Icon(
                      CupertinoIcons.ellipsis,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fundo vermelho com ícone e texto revelado ao arrastar o item.
  Widget _fundoSwipeExcluir(ColorScheme cores) => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 24),
    decoration: BoxDecoration(
      color: cores.error,
      borderRadius: Tema.raioCartao,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CupertinoIcons.delete, color: cores.onError),
        const SizedBox(width: 8),
        Text('Excluir', style: TextStyle(color: cores.onError)),
      ],
    ),
  );
}

/// Contorno tracejado arredondado dos dias sem treino.
class _BordaTracejada extends CustomPainter {
  _BordaTracejada({required this.cor});

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Tema.raioCartao.topLeft,
        ).deflate(0.75),
      );
    final pincel = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metrica in caminho.computeMetrics()) {
      for (var d = 0.0; d < metrica.length; d += 10) {
        canvas.drawPath(metrica.extractPath(d, d + 5), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_BordaTracejada antiga) => antiga.cor != cor;
}
