import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/icones.dart';

/// Chip de filtro (catálogo e filtros dos treinos): borda de 1,5 px e texto
/// em semi-negrito para ler bem; selecionado fica preenchido com a cor
/// principal.
class ChipFiltro extends StatelessWidget {
  const ChipFiltro({
    super.key,
    required this.rotulo,
    required this.selecionado,
    required this.aoSelecionar,
    this.icone,
    this.tooltip,
  });

  final String rotulo;
  final bool selecionado;
  final VoidCallback aoSelecionar;
  final IconeMuque? icone;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final corTexto = selecionado ? cores.onPrimary : cores.onSurface;
    return ChoiceChip(
      avatar: icone == null
          ? null
          : IconeDesenhado(
              icone!,
              tamanho: 18,
              forte: true,
              cor: selecionado ? cores.onPrimary : cores.primary,
            ),
      label: Text(rotulo),
      tooltip: tooltip,
      selected: selecionado,
      onSelected: (_) => aoSelecionar(),
      showCheckmark: false,
      backgroundColor: cores.surfaceContainerLowest,
      selectedColor: cores.primary,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      labelStyle: tema.textTheme.labelLarge?.copyWith(
        color: corTexto,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        width: 1.5,
        color: selecionado
            ? cores.primary
            : cores.outline.withValues(alpha: 0.45),
      ),
    );
  }
}
