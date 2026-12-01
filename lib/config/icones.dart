import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';

/// Um ícone da biblioteca Hugeicons (traço arredondado, vetorial).
typedef IconeMuque = List<List<dynamic>>;

/// Ícones do muque: Hugeicons (estilo "stroke rounded"), um estilo só no
/// app inteiro: navegação inferior, grupos musculares e filtros.
class Icones {
  Icones._();

  static const IconeMuque navPainel = HugeIcons.strokeRoundedHome03;
  static const IconeMuque navTreinos = HugeIcons.strokeRoundedCalendar03;
  static const IconeMuque navExercicios = HugeIcons.strokeRoundedDumbbell01;
  static const IconeMuque navPerfil = HugeIcons.strokeRoundedUserCircle;

  static const IconeMuque todos = HugeIcons.strokeRoundedGridView;

  static const Map<GrupoMuscular, IconeMuque> _porGrupoMuscular = {
    GrupoMuscular.peito: HugeIcons.strokeRoundedBodyWeight,
    GrupoMuscular.costas: HugeIcons.strokeRoundedWorkoutGymnastics,
    GrupoMuscular.pernas: HugeIcons.strokeRoundedBodyPartLeg,
    GrupoMuscular.ombros: HugeIcons.strokeRoundedShoulder,
    GrupoMuscular.bracos: HugeIcons.strokeRoundedBodyPartMuscle,
    GrupoMuscular.abdomen: HugeIcons.strokeRoundedBodyPartSixPack,
    GrupoMuscular.gluteos: HugeIcons.strokeRoundedWorkoutSquats,
    GrupoMuscular.cardio: HugeIcons.strokeRoundedTreadmill01,
    GrupoMuscular.corpoInteiro: HugeIcons.strokeRoundedWorkoutSport,
  };

  /// Um ícone por grupo muscular (requisito 5: treinos têm grupo muscular).
  static IconeMuque doGrupoMuscular(GrupoMuscular grupo) =>
      _porGrupoMuscular[grupo]!;

  /// A wger tem uma categoria a mais (Panturrilhas) que não existe nos
  /// treinos do Supabase; o resto casa pelo mesmo rótulo em português.
  static IconeMuque doCategoriaWger(String rotulo) {
    for (final grupo in GrupoMuscular.values) {
      if (grupo.rotulo == rotulo) return doGrupoMuscular(grupo);
    }
    return rotulo == 'Panturrilhas'
        ? HugeIcons.strokeRoundedRunningShoes
        : HugeIcons.strokeRoundedDumbbell01;
  }
}

/// Desenha um [IconeMuque]. [forte] engrossa o traço (item ativo).
class IconeDesenhado extends StatelessWidget {
  const IconeDesenhado(
    this.icone, {
    super.key,
    this.tamanho = 22,
    this.cor,
    this.forte = false,
  });

  final IconeMuque icone;
  final double tamanho;
  final Color? cor;
  final bool forte;

  @override
  Widget build(BuildContext context) => HugeIcon(
    icon: icone,
    size: tamanho,
    color: cor ?? IconTheme.of(context).color,
    strokeWidth: forte ? 2.0 : 1.6,
  );
}
