import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/capas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/treinos_view_model.dart';
import 'package:app_treino_academia/views/widgets/estado_widgets.dart';
import 'package:app_treino_academia/views/widgets/toque_escala.dart';

/// Abre a lista dos treinos do usuário para colocar [exercicio] num deles.
/// Os treinos do mesmo grupo do exercício aparecem primeiro. Retorna o
/// Treino escolhido (ou null se fechar).
Future<Treino?> escolherTreino(
  BuildContext context, {
  required TreinoRepository repositorio,
  required Exercicio exercicio,
}) => showModalBottomSheet<Treino>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).colorScheme.surface,
  builder: (_) =>
      _EscolherTreinoSheet(repositorio: repositorio, exercicio: exercicio),
);

class _EscolherTreinoSheet extends StatefulWidget {
  const _EscolherTreinoSheet({
    required this.repositorio,
    required this.exercicio,
  });

  final TreinoRepository repositorio;
  final Exercicio exercicio;

  @override
  State<_EscolherTreinoSheet> createState() => _EscolherTreinoSheetState();
}

class _EscolherTreinoSheetState extends State<_EscolherTreinoSheet> {
  late final TreinosViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = TreinosViewModel(widget.repositorio)..carregar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  bool _combina(Treino t) =>
      t.grupoMuscular.rotulo == widget.exercicio.categoria.rotulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adicionar a qual treino?',
                    style: tema.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.exercicio.nome,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(child: _conteudo(context)),
          ],
        ),
      ),
    );
  }

  Widget _conteudo(BuildContext context) => switch (_vm.estado) {
    EstadoTela.carregando => const Padding(
      padding: EdgeInsets.all(40),
      child: EstadoCarregando(mensagem: 'Carregando seus treinos...'),
    ),
    EstadoTela.erro => EstadoMensagem.erro(
      detalhe: _vm.mensagemErro ?? 'Erro desconhecido.',
      aoPressionar: _vm.carregar,
    ),
    EstadoTela.vazio => const EstadoMensagem.vazio(
      titulo: 'Você ainda não tem treinos',
      detalhe:
          'Crie um treino na aba Treinos e volte aqui para '
          'adicionar este exercício.',
    ),
    EstadoTela.sucesso => _lista(context),
  };

  Widget _lista(BuildContext context) {
    final treinos = [..._vm.treinos]
      ..sort((a, b) {
        final porGrupo = (_combina(a) ? 0 : 1) - (_combina(b) ? 0 : 1);
        return porGrupo != 0 ? porGrupo : a.diaSemana - b.diaSemana;
      });
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: treinos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _item(context, treinos[i]),
    );
  }

  Widget _item(BuildContext context, Treino treino) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final combina = _combina(treino);
    return Semantics(
      button: true,
      label: '${treino.nome}, ${DiaSemana.nome(treino.diaSemana)}',
      excludeSemantics: true,
      child: ToqueEscala(
        aoTocar: () => Navigator.pop(context, treino),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: combina
              ? Tema.cartao(
                  cores,
                ).copyWith(border: Border.all(color: cores.primary, width: 1.5))
              : Tema.cartao(cores),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  Capas.doGrupoMuscular(treino.grupoMuscular),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${DiaSemana.nome(treino.diaSemana).toUpperCase()} · '
                      '${treino.grupoMuscular.rotulo.toUpperCase()}',
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: cores.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      treino.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleSmall,
                    ),
                    Text(
                      '${treino.quantidadeExercicios} '
                      '${treino.quantidadeExercicios == 1 ? 'exercício' : 'exercícios'}',
                      style: Tema.numeros(cores.onSurfaceVariant, tamanho: 12),
                    ),
                  ],
                ),
              ),
              if (combina)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cores.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Combina',
                    style: tema.textTheme.labelSmall?.copyWith(
                      color: cores.primary,
                    ),
                  ),
                )
              else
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
}
