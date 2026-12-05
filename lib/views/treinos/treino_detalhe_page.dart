import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/exercicio_do_treino_repository.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/treino_detalhe_view_model.dart';
import 'package:app_treino_academia/views/treinos/treinos_page.dart'
    show confirmarExclusaoTreino;
import 'package:app_treino_academia/views/widgets/barra_topo.dart';
import 'package:app_treino_academia/views/widgets/confirmacao.dart';
import 'package:app_treino_academia/views/widgets/entrada_animada.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// VIEW: detalhe de um treino com a lista de exercícios dele. Daqui o
/// usuário adiciona, edita e remove exercícios, edita ou exclui o treino.
/// Exercício ligado à wger mostra a foto e abre o detalhe dele no toque.
class TreinoDetalhePage extends StatefulWidget {
  const TreinoDetalhePage({
    super.key,
    required this.treinos,
    required this.exercicios,
    required this.treino,
    this.catalogo,
  });

  final TreinoRepository treinos;
  final ExercicioDoTreinoRepository exercicios;
  final Treino treino;

  /// Catálogo da wger. Sem ele (testes), os cartões ficam sem foto.
  final ExercicioRepository? catalogo;

  /// dd/mm/aaaa às hh:mm no fuso do aparelho (sem pacote extra).
  static String formatarData(DateTime data) {
    final d = data.toLocal();
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} às '
        '${dois(d.hour)}:${dois(d.minute)}';
  }

  @override
  State<TreinoDetalhePage> createState() => _TreinoDetalhePageState();
}

class _TreinoDetalhePageState extends State<TreinoDetalhePage> {
  late final TreinoDetalheViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = TreinoDetalheViewModel(
      widget.treinos,
      widget.exercicios,
      treino: widget.treino,
      catalogo: widget.catalogo,
    )..addListener(_mostrarMensagem);
    _vm.carregar();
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

  Future<void> _editarTreino() async {
    final salvou = await Navigator.pushNamed(
      context,
      Rotas.treinoForm,
      arguments: _vm.treino,
    );
    if (salvou == true) await _vm.carregar();
  }

  Future<void> _abrirExercicio(ExercicioDoTreino exercicio) async {
    final salvou = await Navigator.pushNamed(
      context,
      Rotas.exercicioDoTreinoForm,
      arguments: exercicio,
    );
    if (salvou == true) await _vm.carregar();
  }

  /// Mostra o exercício da wger ligado a este (descrição, músculos e a
  /// ilustração do movimento).
  Future<void> _verNoCatalogo(ExercicioDoTreino exercicio) async {
    final encontrado = await _vm.buscarNoCatalogo(exercicio);
    if (encontrado == null || !mounted) return;
    await Navigator.pushNamed(
      context,
      Rotas.exercicioDetalhe,
      arguments: encontrado,
    );
    // De lá dá para "Adicionar a um treino", inclusive a este.
    if (mounted) await _vm.carregar();
  }

  /// Abre a lista da wger já filtrada pelo grupo do treino (treino de
  /// costas → exercícios de costas). Escolhido um, o formulário abre com o
  /// nome preenchido; "Digitar outro" abre o formulário em branco.
  Future<void> _novoExercicio() async {
    final escolha = await Navigator.pushNamed(
      context,
      Rotas.escolherExercicio,
      arguments: (
        categoria: _vm.treino.grupoMuscular.rotulo,
        permitirDigitar: true,
      ),
    );
    if (!mounted || escolha == null) return;
    final doCatalogo = escolha is Exercicio ? escolha : null;
    await _abrirExercicio(
      ExercicioDoTreino(
        treinoId: _vm.treino.id!,
        nome: doCatalogo?.nome ?? '',
        wgerExercicioId: doCatalogo?.id,
      ),
    );
  }

  Future<void> _excluirTreino() async {
    final confirmou = await confirmarExclusaoTreino(context, _vm.treino);
    if (!confirmou) return;
    final excluiu = await _vm.excluirTreino();
    if (excluiu && mounted) Navigator.pop(context);
  }

  /// Swipe para remover: confirma, remove pelo ViewModel e devolve false
  /// para o Dismissible não tirar o item sozinho (quem tira é a lista).
  Future<bool> _confirmarRemocao(ExercicioDoTreino exercicio) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Remover exercício?',
      mensagem: '"${exercicio.nome}" sai deste treino.',
      acao: 'Remover',
    );
    if (confirmou) await _vm.excluirExercicio(exercicio);
    return false;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => Scaffold(
      appBar: BarraTopo(
        titulo: 'Treino',
        acoes: [
          Tooltip(
            message: 'Editar treino',
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _editarTreino,
              child: const Icon(CupertinoIcons.pencil),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _vm.carregar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              _capa(),
              if ((_vm.treino.observacoes ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                _observacoes(),
              ],
              const SizedBox(height: 28),
              _tituloExercicios(),
              const SizedBox(height: 12),
              ..._exercicios(),
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: _editarTreino,
                icon: const Icon(CupertinoIcons.pencil, size: 18),
                label: const Text('Editar treino'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _vm.excluindoTreino ? null : _excluirTreino,
                icon: const Icon(CupertinoIcons.delete, size: 18),
                label: const Text('Excluir treino'),
              ),
              if (_vm.treino.criadoEm != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Criado em '
                  '${TreinoDetalhePage.formatarData(_vm.treino.criadoEm!)}',
                  textAlign: TextAlign.center,
                  style: Tema.numeros(
                    Theme.of(context).colorScheme.onSurfaceVariant,
                    tamanho: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  /// Foto do grupo muscular com o nome do treino por cima.
  Widget _capa() {
    final tema = Theme.of(context);
    final treino = _vm.treino;
    final qtd = _vm.estado == EstadoTela.carregando
        ? treino.quantidadeExercicios
        : _vm.exercicios.length;
    // Altura mínima de 240, mas cresce se o conteúdo precisar.
    return ClipRRect(
      borderRadius: Tema.raioDestaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 240),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Positioned.fill(
              child: Image.asset(
                Capas.doGrupoMuscular(treino.grupoMuscular),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x22000000), Color(0xE6000000)],
                    stops: [0.25, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DiaSemana.nome(treino.diaSemana).toUpperCase(),
                    style: tema.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    treino.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip(CupertinoIcons.flame, treino.grupoMuscular.rotulo),
                      _chip(
                        CupertinoIcons.timer,
                        '${treino.duracaoMinutos} min',
                      ),
                      _chip(
                        CupertinoIcons.list_bullet,
                        '$qtd ${qtd == 1 ? 'exercício' : 'exercícios'}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icone, String texto) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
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

  Widget _observacoes() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Tema.cartao(cores),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(CupertinoIcons.doc_text, size: 20, color: cores.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _vm.treino.observacoes!.trim(),
              style: tema.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tituloExercicios() {
    final tema = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text('Exercícios', style: tema.textTheme.titleLarge)),
        TextButton.icon(
          onPressed: _novoExercicio,
          icon: const Icon(CupertinoIcons.add, size: 18),
          label: const Text('Adicionar'),
        ),
      ],
    );
  }

  List<Widget> _exercicios() => switch (_vm.estado) {
    EstadoTela.carregando => const [
      Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CupertinoActivityIndicator()),
      ),
    ],
    EstadoTela.erro => [
      EstadoMensagem.erro(
        detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
        aoPressionar: _vm.carregar,
      ),
    ],
    EstadoTela.vazio => [_semExercicios()],
    EstadoTela.sucesso => [
      for (var i = 0; i < _vm.exercicios.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: EntradaAnimada(
            indice: i,
            child: _itemExercicio(i + 1, _vm.exercicios[i]),
          ),
        ),
    ],
  };

  Widget _semExercicios() {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: Tema.cartao(cores),
      child: Column(
        children: [
          Icon(CupertinoIcons.square_list, size: 40, color: cores.outline),
          const SizedBox(height: 8),
          Text('Nenhum exercício ainda', style: tema.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Adicione os exercícios com séries, repetições e carga.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: cores.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _novoExercicio,
            icon: const Icon(CupertinoIcons.add, size: 18),
            label: const Text('Adicionar exercício'),
          ),
        ],
      ),
    );
  }

  /// Cartão do exercício. Ligado à wger: mostra a foto e o toque abre o
  /// exercício (como na aba Exercícios); o lápis edita. Digitado: o toque
  /// edita, com o número no lugar da foto.
  Widget _itemExercicio(int numero, ExercicioDoTreino exercicio) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final removendo = _vm.excluindo.contains(exercicio.id);
    final abrindo = _vm.abrindoNoCatalogo == exercicio.id;
    final ligado = _vm.temNoCatalogo(exercicio);
    return Dismissible(
      key: ValueKey(exercicio.id),
      direction: removendo
          ? DismissDirection.none
          : DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmarRemocao(exercicio),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: cores.error,
          borderRadius: Tema.raioCartao,
        ),
        child: Icon(CupertinoIcons.delete, color: cores.onError),
      ),
      child: Semantics(
        button: true,
        hint: ligado
            ? 'Toque para ver como fazer. Deslize para a esquerda para remover.'
            : 'Toque para editar. Deslize para a esquerda para remover.',
        child: ToqueEscala(
          aoTocar: removendo || abrindo
              ? null
              : ligado
                  ? () => _verNoCatalogo(exercicio)
                  : () => _abrirExercicio(exercicio),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: Tema.cartao(cores),
            child: Row(
              children: [
                if (ligado)
                  _foto(numero, exercicio)
                else
                  _numero(numero),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercicio.nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exercicio.resumo,
                        style: Tema.numeros(cores.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (removendo || abrindo)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: CupertinoActivityIndicator(),
                  )
                else ...[
                  if (ligado) _botaoEditar(exercicio),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 18,
                    color: cores.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _numero(int numero) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cores.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$numero',
        style: Tema.numeros(cores.primary, tamanho: 14, peso: FontWeight.w600),
      ),
    );
  }

  /// Foto do exercício na wger, com o número no canto. Enquanto a wger
  /// não responde (ou se ele não tiver ilustração), usa a capa da
  /// categoria, como o catálogo.
  Widget _foto(int numero, ExercicioDoTreino exercicio) {
    final cores = Theme.of(context).colorScheme;
    final doCatalogo = _vm.doCatalogo[exercicio.wgerExercicioId];
    final imagemUrl = doCatalogo?.imagemUrl;
    final Widget imagem;
    if (imagemUrl != null) {
      // Ilustrações da wger têm fundo transparente: fundo branco e
      // contain para o movimento aparecer inteiro.
      imagem = ColoredBox(
        color: Colors.white,
        child: Image.network(
          imagemUrl,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          // A wger não manda CORS: na web, cai para uma <img> comum.
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: (_, _, _) => _capaCategoria(doCatalogo!),
        ),
      );
    } else if (doCatalogo != null) {
      imagem = _capaCategoria(doCatalogo);
    } else {
      imagem = ColoredBox(
        color: cores.primaryContainer,
        child: Icon(CupertinoIcons.photo, color: cores.primary, size: 22),
      );
    }
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imagem,
            ),
          ),
          Positioned(
            left: 4,
            top: 4,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: cores.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$numero',
                style: Tema.numeros(
                  cores.onPrimary,
                  tamanho: 11,
                  peso: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _capaCategoria(Exercicio exercicio) => Image.asset(
    Capas.daCategoriaWger(exercicio.categoria.rotulo),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );

  /// Lápis do exercício ligado à wger (o toque no cartão abre a wger).
  Widget _botaoEditar(ExercicioDoTreino exercicio) => Tooltip(
    message: 'Editar exercício',
    child: CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(40, 40),
      onPressed: () => _abrirExercicio(exercicio),
      child: Icon(
        CupertinoIcons.pencil,
        size: 20,
        semanticLabel: 'Editar ${exercicio.nome}',
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
