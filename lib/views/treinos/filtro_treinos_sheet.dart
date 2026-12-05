import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/views/widgets/chip_filtro.dart';
import 'package:app_treino_academia/models/dia_semana.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';

/// VIEW: painel de filtros da lista de treinos (requisito 7).
/// Devolve o novo filtro, ou null se o usuário fechou sem aplicar.
///
/// A busca por nome fica no campo acima da lista; aqui ficam grupo muscular
/// e dia da semana. O texto da busca atual é mantido no filtro devolvido.
Future<TreinoFiltro?> mostrarFiltroTreinos(
  BuildContext context,
  TreinoFiltro atual,
) => showModalBottomSheet<TreinoFiltro>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => _FiltroTreinosSheet(atual: atual),
);

class _FiltroTreinosSheet extends StatefulWidget {
  const _FiltroTreinosSheet({required this.atual});

  final TreinoFiltro atual;

  @override
  State<_FiltroTreinosSheet> createState() => _FiltroTreinosSheetState();
}

class _FiltroTreinosSheetState extends State<_FiltroTreinosSheet> {
  late GrupoMuscular? _grupo = widget.atual.grupoMuscular;
  late int? _dia = widget.atual.diaSemana;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Os chips rolam; os botões ficam sempre visíveis embaixo,
            // mesmo em celular pequeno ou na horizontal.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Filtrar treinos', style: tema.textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Text('Grupo muscular', style: tema.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChipFiltro(
                          rotulo: 'Todos',
                          selecionado: _grupo == null,
                          aoSelecionar: () => setState(() => _grupo = null),
                        ),
                        for (final g in GrupoMuscular.values)
                          ChipFiltro(
                            rotulo: g.rotulo,
                            icone: Icones.doGrupoMuscular(g),
                            selecionado: _grupo == g,
                            aoSelecionar: () => setState(() => _grupo = g),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Dia da semana', style: tema.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChipFiltro(
                          rotulo: 'Todos',
                          selecionado: _dia == null,
                          aoSelecionar: () => setState(() => _dia = null),
                        ),
                        for (final dia in DiaSemana.nomes.keys)
                          ChipFiltro(
                            rotulo: DiaSemana.curto(dia),
                            tooltip: DiaSemana.nome(dia),
                            selecionado: _dia == dia,
                            aoSelecionar: () => setState(() => _dia = dia),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context, const TreinoFiltro()),
                      child: const Text('Limpar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(
                        context,
                        widget.atual.copyWith(
                          grupoMuscular: _grupo,
                          diaSemana: _dia,
                          limparGrupo: _grupo == null,
                          limparDia: _dia == null,
                        ),
                      ),
                      child: const Text('Aplicar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
