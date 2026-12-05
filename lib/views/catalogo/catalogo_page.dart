import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/views/widgets/chip_filtro.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/categoria_exercicio.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/viewmodels/catalogo_view_model.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/entrada_animada.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: catálogo de exercícios da API pública wger (requisito 3).
/// Trata os 4 estados: carregando, sucesso, vazio e erro.
///
/// Em [modoEscolha] (aberto pelo formulário de exercício do treino), tocar
/// num exercício devolve ele para a tela anterior em vez de abrir o detalhe.
class CatalogoPage extends StatefulWidget {
  const CatalogoPage({
    super.key,
    required this.repositorio,
    this.modoEscolha = false,
    this.categoriaInicial,
    this.permitirDigitar = false,
  });

  final ExercicioRepository repositorio;
  final bool modoEscolha;

  /// Rótulo da categoria já filtrada ao abrir (ex.: "Costas").
  final String? categoriaInicial;

  /// Em [modoEscolha]: mostra "Digitar outro", que volta [digitarOutro].
  final bool permitirDigitar;

  /// Resultado quando a pessoa prefere digitar um exercício fora da lista.
  static const digitarOutro = 'digitar';

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  late final CatalogoViewModel _vm;
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = CatalogoViewModel(
      widget.repositorio,
      rotuloInicial: widget.categoriaInicial,
    )..carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    _vm.dispose();
    super.dispose();
  }

  // A navegação fica na View (requisito 2).
  void _tocarExercicio(Exercicio exercicio) => widget.modoEscolha
      ? Navigator.pop(context, exercicio)
      : Navigator.pushNamed(
          context,
          Rotas.exercicioDetalhe,
          arguments: exercicio,
        );

  void _limparBusca() {
    _buscaController.clear();
    _vm.limparBusca();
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
            title: Text(
              widget.modoEscolha ? 'ESCOLHER' : 'EXERCÍCIOS',
            ),
            leading: widget.modoEscolha ? const BotaoVoltar() : null,
            actions: [
              if (widget.modoEscolha && widget.permitirDigitar)
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, CatalogoPage.digitarOutro),
                  child: const Text('Digitar outro'),
                ),
            ],
            automaticallyImplyLeading: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: CupertinoSearchTextField(
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerLowest,
                  controller: _buscaController,
                  placeholder: 'Buscar exercício',
                  onChanged: _vm.buscar,
                  onSuffixTap: _limparBusca,
                ),
              ),
            ),
          ),
          if (_vm.categorias.isNotEmpty)
            SliverPersistentHeader(
              pinned: true,
              delegate: _ChipsCategoriasDelegate(_chipsCategorias()),
            ),
          CupertinoSliverRefreshControl(onRefresh: _vm.carregar),
          ..._corpo(),
        ],
      ),
    ),
  );

  /// A categoria do treino (ex.: Costas) vem logo depois de "Todos",
  /// para o filtro já aplicado ficar à vista.
  List<CategoriaExercicio> _categoriasEmOrdem() {
    final inicial = widget.categoriaInicial;
    if (inicial == null) return _vm.categorias;
    return [
      ..._vm.categorias.where((c) => c.rotulo == inicial),
      ..._vm.categorias.where((c) => c.rotulo != inicial),
    ];
  }

  Widget _chipsCategorias() {
    // Mesmo fundo da barra de título: busca e categorias formam um bloco.
    return ColoredBox(
      color: Tema.fundoTopo(Theme.of(context).colorScheme),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChipFiltro(
              rotulo: 'Todos',
              selecionado: _vm.categoriaSelecionada == null,
              aoSelecionar: () => _vm.selecionarCategoria(null),
            ),
          ),
          for (final categoria in _categoriasEmOrdem())
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChipFiltro(
                rotulo: categoria.rotulo,
                icone: Icones.doCategoriaWger(categoria.rotulo),
                selecionado: _vm.categoriaSelecionada?.id == categoria.id,
                aoSelecionar: () => _vm.selecionarCategoria(categoria),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _corpo() => switch (_vm.estado) {
    EstadoTela.carregando => const [
      SliverFillRemaining(
        hasScrollBody: false,
        child: EstadoCarregando(mensagem: 'Buscando exercícios na wger...'),
      ),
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
    EstadoTela.vazio => [
      SliverFillRemaining(
        hasScrollBody: false,
        child: _vm.busca.trim().isNotEmpty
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
      ),
    ],
    EstadoTela.sucesso => _lista(),
  };

  List<Widget> _lista() {
    final itens = _vm.exerciciosVisiveis;
    final temRodape = _vm.temMais;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        sliver: SliverList.separated(
          itemCount: itens.length,
          separatorBuilder: (context, i) => const SizedBox(height: 12),
          itemBuilder: (context, i) =>
              EntradaAnimada(indice: i, child: _itemExercicio(itens[i])),
        ),
      ),
      if (temRodape)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          sliver: SliverToBoxAdapter(child: _rodape()),
        ),
      // Espaço para a barra de navegação flutuante (só na aba).
      SliverToBoxAdapter(
        child: SizedBox(
          height: widget.modoEscolha ? 24 : Tema.espacoBarraInferior,
        ),
      ),
    ];
  }

  /// Cartão com a foto de capa da categoria e o nome por cima. O Hero liga
  /// a foto à capa do detalhe, numa transição compartilhada.
  Widget _itemExercicio(Exercicio exercicio) {
    final tema = Theme.of(context);
    final detalhes = [
      exercicio.categoria.rotulo,
      ...exercicio.musculos.take(2),
    ].join(' • ');
    return ToqueEscala(
      aoTocar: () => _tocarExercicio(exercicio),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'exercicio-${exercicio.id}',
                child: Image.asset(
                  Capas.daCategoriaWger(exercicio.categoria.rotulo),
                  fit: BoxFit.cover,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercicio.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detalhes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rodape() => Column(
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
          child: CupertinoActivityIndicator(),
        )
      else
        OutlinedButton(
          onPressed: _vm.carregarMais,
          child: Text(
            _vm.erroCarregarMais == null ? 'Carregar mais' : 'Tentar novamente',
          ),
        ),
    ],
  );
}

/// Fixa a barra de categorias logo abaixo da barra de navegação,
/// estilo iOS (como o seletor de gênero do Apple Music).
class _ChipsCategoriasDelegate extends SliverPersistentHeaderDelegate {
  const _ChipsCategoriasDelegate(this.child);

  final Widget child;
  static const _altura = 56.0;

  @override
  double get minExtent => _altura;

  @override
  double get maxExtent => _altura;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(_ChipsCategoriasDelegate oldDelegate) =>
      oldDelegate.child != child;
}
