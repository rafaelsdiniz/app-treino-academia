import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/painel_view_model.dart';
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/entrada_animada.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: painel inicial. Saudação, o treino de hoje (foto, exercícios e
/// atalho para abrir), os primeiros passos de quem acabou de chegar, a
/// semana em barras e os próximos treinos.
class PainelPage extends StatefulWidget {
  const PainelPage({
    super.key,
    required this.deps,
    required this.ativa,
    required this.aoAbrirAba,
    this.usuarioId,
    this.nome,
  });

  final Dependencias deps;

  /// true quando a aba está visível; ao voltar para ela, recarrega.
  final bool ativa;

  /// Trocar de aba é da HomePage (não é uma rota nova).
  final ValueChanged<int> aoAbrirAba;

  final String? usuarioId;

  /// Primeiro nome, para a saudação.
  final String? nome;

  // Índices das abas da HomePage.
  static const abaTreinos = 1;
  static const abaExercicios = 2;
  static const abaPerfil = 3;

  @override
  State<PainelPage> createState() => _PainelPageState();
}

class _PainelPageState extends State<PainelPage> {
  late final PainelViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = PainelViewModel(
      widget.deps.treinos,
      widget.deps.exerciciosDoTreino,
      perfis: widget.deps.perfis,
      preferencias: widget.deps.preferencias,
      usuarioId: widget.usuarioId,
    )..carregar();
  }

  @override
  void didUpdateWidget(PainelPage antigo) {
    super.didUpdateWidget(antigo);
    if (widget.ativa && !antigo.ativa) _vm.carregar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  // ---------- Navegação (fica na View) ----------

  Future<void> _abrirDetalhe(Treino treino) async {
    await Navigator.pushNamed(context, Rotas.treinoDetalhe, arguments: treino);
    await _vm.carregar();
  }

  void _abrirAba(int aba) => widget.aoAbrirAba(aba);

  Future<void> _novoTreino() async {
    final salvou = await Navigator.pushNamed(context, Rotas.treinoForm);
    if (salvou == true) await _vm.carregar();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BarraTopo(titulo: 'Painel'),
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => RefreshIndicator(
        onRefresh: _vm.carregar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            8,
            20,
            Tema.espacoBarraInferior,
          ),
          children: _corpo(),
        ),
      ),
    ),
  );

  List<Widget> _corpo() => switch (_vm.estado) {
    EstadoTela.carregando => const [
      Padding(padding: EdgeInsets.only(top: 120), child: EstadoCarregando()),
    ],
    EstadoTela.erro => [
      EstadoMensagem.erro(
        detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
        aoPressionar: _vm.carregar,
      ),
    ],
    EstadoTela.vazio => [
      _saudacao(),
      _planoSugerido(),
      _tituloSecao('Primeiros passos'),
      _primeirosPassos(),
      _tituloSecao(
        'Explore por grupo',
        acao: 'Ver catálogo',
        aoTocarAcao: () => _abrirAba(PainelPage.abaExercicios),
      ),
      _gruposMusculares(),
    ],
    EstadoTela.sucesso => [
      _saudacao(),
      _cartaoHoje(),
      if (!_vm.primeirosPassosConcluidos) ...[
        _tituloSecao('Primeiros passos'),
        _primeirosPassos(),
      ],
      ..._exerciciosDeHoje(),
      _tituloSecao('Sua semana'),
      _semana(),
      ..._proximos(),
    ],
  };

  /// Na foto do supino o rosto do atleta fica à direita, na parte de cima.
  static const _alinhamentoSupino = Alignment(0.2, -0.3);

  // ---------- Saudação ----------

  static const _meses = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  Widget _saudacao() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final agora = DateTime.now();
    final periodo = agora.hour < 12
        ? 'Bom dia'
        : agora.hour < 18
        ? 'Boa tarde'
        : 'Boa noite';
    final nome = widget.nome;
    final data =
        '${DiaSemana.nome(agora.weekday)}, ${agora.day} de ${_meses[agora.month - 1]}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.toUpperCase(),
            style: tema.textTheme.labelMedium?.copyWith(
              color: cores.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nome == null || nome.isEmpty ? periodo : '$periodo, $nome',
            style: tema.textTheme.headlineLarge,
          ),
        ],
      ),
    );
  }

  // ---------- Primeiros passos ----------

  /// Checklist que guia quem acabou de chegar pelas partes do app.
  Widget _primeirosPassos() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final feitos = _vm.passosFeitos;
    const total = PainelViewModel.totalPassos;
    return Container(
      decoration: Tema.cartao(cores),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    feitos == total
                        ? 'Tudo pronto!'
                        : 'Conheça o muque em 4 passos',
                    style: tema.textTheme.titleSmall,
                  ),
                ),
                Text(
                  '$feitos de $total',
                  style: Tema.numeros(cores.primary, peso: FontWeight.w700),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: feitos / total),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, valor, _) => LinearProgressIndicator(
                  value: valor,
                  minHeight: 6,
                  backgroundColor: cores.surfaceContainerHigh,
                  color: cores.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _passo(
            feito: true,
            titulo: 'Criar sua conta',
            detalhe: 'Feito! Bem-vindo(a).',
          ),
          _passo(
            feito: _vm.semanaMontada,
            titulo: 'Montar sua semana',
            detalhe: 'Use o plano sugerido ou crie seus treinos.',
            aoTocar: () => _abrirAba(PainelPage.abaTreinos),
          ),
          _passo(
            feito: _vm.perfilCompleto,
            titulo: 'Completar seu perfil',
            detalhe: 'Objetivo, nível, peso e altura.',
            aoTocar: () => _abrirAba(PainelPage.abaPerfil),
          ),
          _passo(
            feito: _vm.catalogoExplorado,
            titulo: 'Explorar exercícios',
            detalhe: 'Veja fotos e os músculos de cada um.',
            aoTocar: () => _abrirAba(PainelPage.abaExercicios),
            ultimo: true,
          ),
        ],
      ),
    );
  }

  Widget _passo({
    required bool feito,
    required String titulo,
    required String detalhe,
    VoidCallback? aoTocar,
    bool ultimo = false,
  }) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Semantics(
      button: !feito && aoTocar != null,
      label: '$titulo, ${feito ? 'feito' : 'a fazer'}',
      excludeSemantics: true,
      child: ToqueEscala(
        aoTocar: feito ? null : aoTocar,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 12, ultimo ? 16 : 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: feito ? cores.primary : Colors.transparent,
                  border: Border.all(
                    color: feito ? cores.primary : cores.outlineVariant,
                    width: 1.5,
                  ),
                ),
                child: feito
                    ? Icon(
                        CupertinoIcons.checkmark_alt,
                        size: 16,
                        color: cores.onPrimary,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: feito ? cores.onSurfaceVariant : cores.onSurface,
                        decoration: feito ? TextDecoration.lineThrough : null,
                        decorationColor: cores.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      detalhe,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: cores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!feito && aoTocar != null)
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: cores.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Explore por grupo ----------

  static const _gruposDestaque = [
    GrupoMuscular.peito,
    GrupoMuscular.costas,
    GrupoMuscular.pernas,
    GrupoMuscular.ombros,
    GrupoMuscular.bracos,
    GrupoMuscular.abdomen,
  ];

  /// Carrossel de fotos por grupo muscular; leva ao catálogo.
  Widget _gruposMusculares() {
    final tema = Theme.of(context);
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _gruposDestaque.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final grupo = _gruposDestaque[i];
          return EntradaAnimada(
            indice: i,
            child: Semantics(
              button: true,
              label: 'Exercícios de ${grupo.rotulo}',
              excludeSemantics: true,
              child: ToqueEscala(
                aoTocar: () => _abrirAba(PainelPage.abaExercicios),
                child: ClipRRect(
                  borderRadius: Tema.raioCartao,
                  child: SizedBox(
                    width: 124,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          Capas.doGrupoMuscular(grupo),
                          fit: BoxFit.cover,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x1A000000), Color(0xD9000000)],
                              stops: [0.3, 1],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: IconeDesenhado(
                                  Icones.doGrupoMuscular(grupo),
                                  tamanho: 18,
                                  forte: true,
                                  cor: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                grupo.rotulo,
                                style: tema.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Treino de hoje ----------

  /// Foto grande com o treino de hoje por cima (ou "dia de descanso").
  Widget _cartaoHoje() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final treino = _vm.treinoDeHoje;
    return _CapaComFoto(
      imagem: treino == null
          ? Capas.treinoDeHoje
          : Capas.doGrupoMuscular(treino.grupoMuscular),
      alinhamento: treino == null ? _alinhamentoSupino : Alignment.center,
      selo: treino == null
          ? 'HOJE • ${DiaSemana.nome(_vm.hoje).toUpperCase()}'
          : 'TREINO DE HOJE',
      rotuloAcessivel: 'Treino de hoje',
      children: [
        Text(
          treino?.nome ?? 'Dia de descanso',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tema.textTheme.headlineLarge?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 10),
        if (treino != null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chipFoto(CupertinoIcons.timer, '${treino.duracaoMinutos} min'),
              _chipFoto(
                CupertinoIcons.list_bullet,
                _qtdExercicios(treino.quantidadeExercicios),
              ),
              _chipFoto(CupertinoIcons.flame, treino.grupoMuscular.rotulo),
            ],
          )
        else
          Text(
            'Recupere bem. O próximo treino está logo abaixo.',
            style: tema.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        const SizedBox(height: 18),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: cores.surfaceContainerLowest,
            foregroundColor: cores.primary,
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 22),
          ),
          iconAlignment: IconAlignment.end,
          onPressed: treino != null
              ? () => _abrirDetalhe(treino)
              : () => _abrirAba(PainelPage.abaTreinos),
          icon: const Icon(CupertinoIcons.arrow_right, size: 18),
          label: Text(treino != null ? 'Começar treino' : 'Ver minha semana'),
        ),
      ],
    );
  }

  Widget _chipFoto(IconData icone, String texto) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: Colors.white),
        const SizedBox(width: 6),
        Text(texto, style: Tema.numeros(Colors.white, tamanho: 12)),
      ],
    ),
  );

  static String _qtdExercicios(int qtd) =>
      '$qtd ${qtd == 1 ? 'exercício' : 'exercícios'}';

  /// Lista dos exercícios do treino de hoje (só quando há treino hoje).
  List<Widget> _exerciciosDeHoje() {
    final treino = _vm.treinoDeHoje;
    if (treino == null) return const [];
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final exercicios = _vm.exerciciosDeHoje;
    return [
      _tituloSecao(
        'Exercícios de hoje',
        acao: 'Editar',
        aoTocarAcao: () => _abrirDetalhe(treino),
      ),
      if (exercicios.isEmpty)
        ToqueEscala(
          aoTocar: () => _abrirDetalhe(treino),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: Tema.cartao(cores),
            child: Row(
              children: [
                Icon(CupertinoIcons.add_circled, color: cores.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Esse treino ainda não tem exercícios. Toque para adicionar.',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      else
        Container(
          decoration: Tema.cartao(cores),
          child: Column(
            children: [
              for (var i = 0; i < exercicios.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 62,
                    color: cores.outlineVariant.withValues(alpha: 0.5),
                  ),
                EntradaAnimada(
                  indice: i,
                  child: _linhaExercicio(i + 1, exercicios[i]),
                ),
              ],
            ],
          ),
        ),
    ];
  }

  Widget _linhaExercicio(int numero, ExercicioDoTreino exercicio) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cores.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$numero',
              style: Tema.numeros(cores.primary, peso: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              exercicio.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Text(exercicio.resumo, style: Tema.numeros(cores.onSurfaceVariant)),
        ],
      ),
    );
  }

  // ---------- Sua semana ----------

  /// Totais da semana e uma barra por dia (altura = minutos de treino).
  Widget _semana() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final minutos = _vm.minutosPorDia;
    final maior = minutos.reduce((a, b) => a > b ? a : b);
    return Semantics(
      container: true,
      label:
          'Sua semana: ${_vm.diasDeTreino} dias de treino, '
          '${_vm.minutosNaSemana} minutos e ${_vm.totalExercicios} exercícios.',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: Tema.cartao(cores),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _total('${_vm.diasDeTreino}', 'dias')),
                  Expanded(child: _total('${_vm.minutosNaSemana}', 'minutos')),
                  Expanded(
                    child: _total('${_vm.totalExercicios}', 'exercícios'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 96,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var dia = 1; dia <= 7; dia++)
                      Expanded(
                        child: _barraDoDia(
                          dia: dia,
                          fracao: maior == 0 ? 0 : minutos[dia - 1] / maior,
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

  Widget _total(String valor, String rotulo) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: Tema.numeros(
            cores.onSurface,
            tamanho: 24,
            peso: FontWeight.w700,
          ),
        ),
        Text(
          rotulo,
          style: tema.textTheme.labelMedium?.copyWith(
            color: cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _barraDoDia({required int dia, required double fracao}) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final ehHoje = dia == _vm.hoje;
    final temTreino = fracao > 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fracao),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, valor, _) => Container(
            width: 22,
            height: 6 + 62 * valor,
            decoration: BoxDecoration(
              color: ehHoje
                  ? cores.primary
                  : temTreino
                  ? cores.primary.withValues(alpha: 0.28)
                  : cores.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          DiaSemana.curto(dia).toUpperCase(),
          style: tema.textTheme.labelSmall?.copyWith(
            color: ehHoje ? cores.primary : cores.onSurfaceVariant,
            fontWeight: ehHoje ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ---------- Próximos treinos ----------

  /// Carrossel com a foto de cada próximo treino.
  List<Widget> _proximos() {
    final proximos = _vm.proximos;
    if (proximos.isEmpty) return const [];
    return [
      _tituloSecao(
        'Próximos treinos',
        acao: 'Ver todos',
        aoTocarAcao: () => _abrirAba(PainelPage.abaTreinos),
      ),
      SizedBox(
        height: 196,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: proximos.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) =>
              EntradaAnimada(indice: i, child: _cartaoProximo(proximos[i])),
        ),
      ),
    ];
  }

  Widget _cartaoProximo(Treino treino) {
    final tema = Theme.of(context);
    return Semantics(
      button: true,
      label:
          '${DiaSemana.nome(treino.diaSemana)}: ${treino.nome}, '
          '${treino.duracaoMinutos} minutos',
      child: ExcludeSemantics(
        child: ToqueEscala(
          aoTocar: () => _abrirDetalhe(treino),
          child: ClipRRect(
            borderRadius: Tema.raioCartao,
            child: SizedBox(
              width: 156,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    Capas.doGrupoMuscular(treino.grupoMuscular),
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x14000000), Color(0xD9000000)],
                        stops: [0.3, 1],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SeloFoto(
                          DiaSemana.curto(treino.diaSemana).toUpperCase(),
                        ),
                        const Spacer(),
                        Text(
                          treino.nome,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${treino.duracaoMinutos} min • '
                          '${treino.quantidadeExercicios} ex.',
                          style: Tema.numeros(
                            Colors.white.withValues(alpha: 0.85),
                            tamanho: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Sem treinos ----------

  /// Conta sem nenhum treino: oferece o plano pronto ou começar do zero.
  Widget _planoSugerido() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return _CapaComFoto(
      imagem: Capas.treinoDeHoje,
      alinhamento: _alinhamentoSupino,
      selo: 'COMECE POR AQUI',
      rotuloAcessivel: 'Plano sugerido',
      alturaFoto: 250,
      children: [
        Text(
          'Monte sua semana em um toque',
          style: tema.textTheme.headlineLarge?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          'Um plano de segunda a sexta, com exercícios, séries e cargas. '
          'Depois é só ajustar do seu jeito.',
          style: tema.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cores.surfaceContainerLowest,
            foregroundColor: cores.primary,
            minimumSize: const Size.fromHeight(50),
          ),
          onPressed: _vm.montandoPlano ? null : _vm.usarPlanoSugerido,
          child: _vm.montandoPlano
              ? const CupertinoActivityIndicator()
              : const Text('Usar plano sugerido'),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(44),
          ),
          onPressed: _vm.montandoPlano ? null : _novoTreino,
          child: const Text('Criar do zero'),
        ),
      ],
    );
  }

  /// Título de seção em caixa alta, com uma ação opcional à direita.
  Widget _tituloSecao(
    String titulo, {
    String? acao,
    VoidCallback? aoTocarAcao,
  }) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 0, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                titulo.toUpperCase(),
                style: tema.textTheme.labelMedium?.copyWith(
                  color: cores.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          ),
          if (acao != null)
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(44, 32),
              onPressed: aoTocarAcao,
              child: Text(
                acao,
                style: tema.textTheme.labelLarge?.copyWith(
                  color: cores.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cartão grande: a foto ocupa o topo e se funde num fundo escuro, onde
/// fica o conteúdo. Assim o texto nunca cobre o assunto da foto. O cartão
/// cresce com o conteúdo (nome comprido, fonte grande de acessibilidade).
class _CapaComFoto extends StatelessWidget {
  const _CapaComFoto({
    required this.imagem,
    required this.selo,
    required this.rotuloAcessivel,
    required this.children,
    this.alturaFoto = 230,
    this.alinhamento = Alignment.center,
  });

  final String imagem;
  final Alignment alinhamento;
  final String selo;
  final String rotuloAcessivel;
  final List<Widget> children;
  final double alturaFoto;

  /// Quase preto, puxado para o marrom do laranja da marca.
  static const _fundo = Color(0xFF16110E);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: rotuloAcessivel,
    child: ClipRRect(
      borderRadius: Tema.raioDestaque,
      child: ColoredBox(
        color: _fundo,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: alturaFoto,
              child: Image.asset(
                imagem,
                fit: BoxFit.cover,
                alignment: alinhamento,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: alturaFoto + 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0x00000000), _fundo],
                    stops: [0, 0.35, 1],
                  ),
                ),
              ),
            ),
            Positioned(top: 18, left: 18, child: _SeloFoto(selo)),
            Padding(
              padding: EdgeInsets.fromLTRB(20, alturaFoto - 52, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Selo translúcido em cima de foto ("TREINO DE HOJE", "SEG").
class _SeloFoto extends StatelessWidget {
  const _SeloFoto(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      // Escuro translúcido: lê bem sobre foto clara ou escura.
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
    ),
    child: Text(
      texto,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: Colors.white, letterSpacing: 1.2),
    ),
  );
}
