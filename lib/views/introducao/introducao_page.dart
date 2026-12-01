import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';

/// VIEW: apresentação do app em 4 passos, mostrada no primeiro acesso
/// (e de novo pelo Perfil). Só desenha; quem decide quando mostrar é o
/// EntradaViewModel. [aoConcluir] é chamado em "Começar" e em "Pular".
class IntroducaoPage extends StatefulWidget {
  const IntroducaoPage({
    super.key,
    required this.aoConcluir,
    this.nome,
    this.paginaInicial = 0,
  });

  /// Passo aberto ao entrar (0 = boas-vindas).
  final int paginaInicial;

  final VoidCallback aoConcluir;

  /// Primeiro nome do usuário, para a saudação do primeiro passo.
  final String? nome;

  @override
  State<IntroducaoPage> createState() => _IntroducaoPageState();
}

class _IntroducaoPageState extends State<IntroducaoPage> {
  late final _paginas = PageController(initialPage: widget.paginaInicial);
  late int _atual = widget.paginaInicial;

  static const _total = 4;

  bool get _ultima => _atual == _total - 1;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _avancar() {
    if (_ultima) {
      widget.aoConcluir();
      return;
    }
    _paginas.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    // Na primeira página a foto ocupa a tela; nas outras, fundo branco.
    final sobreFoto = _atual == 0;
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _paginas,
            onPageChanged: (i) => setState(() => _atual = i),
            children: [
              _BoasVindas(nome: widget.nome),
              const _Passo(
                selo: 'TREINOS',
                titulo: 'Monte sua semana',
                texto:
                    'Um treino para cada dia, com os exercícios, séries, '
                    'repetições e carga. Edite quando quiser.',
                ilustracao: _MiniSemana(),
              ),
              const _Passo(
                selo: 'EXERCÍCIOS',
                titulo: 'Descubra exercícios novos',
                texto:
                    'Um catálogo com fotos e os músculos trabalhados. '
                    'Achou um bom? Coloque direto no seu treino.',
                ilustracao: _MiniCatalogo(),
              ),
              const _Passo(
                selo: 'PAINEL',
                titulo: 'Seu dia em um olhar',
                texto:
                    'O Painel mostra o treino de hoje e quanto você vai '
                    'treinar na semana. É só abrir e começar.',
                ilustracao: _MiniPainel(),
              ),
            ],
          ),
          // Barra de cima: "Pular".
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                child: AnimatedOpacity(
                  opacity: _ultima ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: sobreFoto
                          ? Colors.white
                          : cores.onSurfaceVariant,
                    ),
                    onPressed: _ultima ? null : widget.aoConcluir,
                    child: const Text('Pular'),
                  ),
                ),
              ),
            ),
          ),
          // Rodapé: indicador de página e botão.
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Pontos(atual: _atual, total: _total, claro: sobreFoto),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: sobreFoto
                              ? FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: cores.primary,
                                )
                              : null,
                          onPressed: _avancar,
                          child: Text(
                            _ultima
                                ? 'Começar a treinar'
                                : _atual == 0
                                ? 'Conhecer o app'
                                : 'Continuar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Passo 1: foto de supino em tela cheia com a saudação.
class _BoasVindas extends StatelessWidget {
  const _BoasVindas({this.nome});

  final String? nome;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    const fundo = Color(0xFF16110E);
    return ColoredBox(
      color: fundo,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // A foto fica na parte de cima; o texto, no fundo escuro embaixo.
          FractionallySizedBox(
            alignment: Alignment.topCenter,
            heightFactor: 0.64,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  Capas.treinoDeHoje,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.35, 0),
                  excludeFromSemantics: true,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x66000000), Color(0x00000000), fundo],
                      stops: [0, 0.3, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Image.asset(
                          'assets/marca/simbolo.png',
                          semanticLabel: 'muque',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        nome == null || nome!.isEmpty
                            ? 'Bem-vindo(a) ao muque'
                            : 'Bora treinar,\n$nome?',
                        style: tema.textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Seus treinos da semana, os exercícios e o seu dia na '
                        'academia, organizados num só lugar.',
                        style: tema.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Passos 2 a 4: ilustração em cima (um pedaço da tela de verdade) e
/// texto embaixo.
class _Passo extends StatelessWidget {
  const _Passo({
    required this.selo,
    required this.titulo,
    required this.texto,
    required this.ilustracao,
  });

  final String selo;
  final String titulo;
  final String texto;
  final Widget ilustracao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 150),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fundo pêssego atrás da ilustração.
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        cores.primaryContainer,
                        cores.primaryContainer.withValues(alpha: 0.35),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: ExcludeSemantics(child: ilustracao),
                ),
                const SizedBox(height: 32),
                Text(
                  selo,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: cores.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.displayMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyLarge?.copyWith(
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Indicador de página: o ponto atual vira um traço comprido.
class _Pontos extends StatelessWidget {
  const _Pontos({
    required this.atual,
    required this.total,
    required this.claro,
  });

  final int atual;
  final int total;
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ativo = claro ? Colors.white : cores.primary;
    final inativo = claro
        ? Colors.white.withValues(alpha: 0.4)
        : cores.outlineVariant;
    return Semantics(
      label: 'Passo ${atual + 1} de $total',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == atual ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == atual ? ativo : inativo,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- Ilustrações (pedaços simplificados das telas do app) ----------

class _MiniSemana extends StatelessWidget {
  const _MiniSemana();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _MiniTreino('SEG', 'Peito e tríceps', '55 min', GrupoMuscular.peito),
      SizedBox(height: 10),
      _MiniTreino('TER', 'Costas e bíceps', '60 min', GrupoMuscular.costas),
      SizedBox(height: 10),
      _MiniTreino('QUA', 'Pernas completo', '65 min', GrupoMuscular.pernas),
    ],
  );
}

class _MiniTreino extends StatelessWidget {
  const _MiniTreino(this.dia, this.nome, this.duracao, this.grupo);

  final String dia;
  final String nome;
  final String duracao;
  final GrupoMuscular grupo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cores.surfaceContainerLowest,
        borderRadius: Tema.raioCartao,
        boxShadow: [
          BoxShadow(
            color: cores.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              Capas.doGrupoMuscular(grupo),
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dia,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: cores.primary,
                    letterSpacing: 1,
                  ),
                ),
                Text(nome, style: tema.textTheme.titleSmall),
              ],
            ),
          ),
          Text(duracao, style: Tema.numeros(cores.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _MiniCatalogo extends StatelessWidget {
  const _MiniCatalogo();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    Widget chip(String rotulo, IconeMuque icone, {bool ativo = false}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: ativo ? cores.primary : cores.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconeDesenhado(
                icone,
                tamanho: 14,
                forte: true,
                cor: ativo ? cores.onPrimary : cores.primary,
              ),
              const SizedBox(width: 4),
              Text(
                rotulo,
                style: tema.textTheme.labelMedium?.copyWith(
                  color: ativo ? cores.onPrimary : cores.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
    Widget foto(String imagem, String nome, String musculos) => Expanded(
      child: ClipRRect(
        borderRadius: Tema.raioCartao,
        child: SizedBox(
          height: 132,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagem, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xCC000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: tema.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      musculos,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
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
    return Column(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            chip(
              'Peito',
              Icones.doGrupoMuscular(GrupoMuscular.peito),
              ativo: true,
            ),
            chip('Costas', Icones.doGrupoMuscular(GrupoMuscular.costas)),
            chip('Pernas', Icones.doGrupoMuscular(GrupoMuscular.pernas)),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            foto(Capas.treinoDeHoje, 'Supino reto', 'Peito · Tríceps'),
            const SizedBox(width: 10),
            foto(
              Capas.doGrupoMuscular(GrupoMuscular.ombros),
              'Desenvolvimento',
              'Ombros',
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniPainel extends StatelessWidget {
  const _MiniPainel();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    const alturas = [0.7, 0.85, 1.0, 0.75, 0.9, 0.0, 0.0];
    const dias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cores.surfaceContainerLowest,
        borderRadius: Tema.raioCartao,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cores.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedFire,
                  size: 18,
                  color: cores.primary,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TREINO DE HOJE',
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: cores.primary,
                        letterSpacing: 1,
                      ),
                    ),
                    Text('Peito e tríceps', style: tema.textTheme.titleSmall),
                  ],
                ),
              ),
              Text('5 dias', style: Tema.numeros(cores.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 70,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 18,
                          height: 6 + 40 * alturas[i],
                          decoration: BoxDecoration(
                            color: i == 0
                                ? cores.primary
                                : alturas[i] > 0
                                ? cores.primary.withValues(alpha: 0.28)
                                : cores.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dias[i],
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: cores.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
