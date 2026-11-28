import 'package:app_treino_academia/models/grupo_muscular.dart';

/// MODEL: filtros aplicados na CONSULTA ao Supabase (requisito 7).
/// Campo null/vazio = filtro desligado.
class TreinoFiltro {
  const TreinoFiltro({this.busca = '', this.grupoMuscular, this.diaSemana});

  /// Texto buscado no nome do treino (ilike).
  final String busca;
  final GrupoMuscular? grupoMuscular;

  /// 1 = segunda ... 7 = domingo.
  final int? diaSemana;

  bool get vazio =>
      busca.trim().isEmpty && grupoMuscular == null && diaSemana == null;

  /// Quantos filtros estão ligados (número do Badge no ícone de filtro).
  int get quantidadeAtivos =>
      (busca.trim().isEmpty ? 0 : 1) +
      (grupoMuscular == null ? 0 : 1) +
      (diaSemana == null ? 0 : 1);

  /// Copia trocando só o que foi passado. Como null já significa "não mudar",
  /// os campos opcionais são desligados com [limparGrupo] e [limparDia].
  TreinoFiltro copyWith({
    String? busca,
    GrupoMuscular? grupoMuscular,
    int? diaSemana,
    bool limparGrupo = false,
    bool limparDia = false,
  }) =>
      TreinoFiltro(
        busca: busca ?? this.busca,
        grupoMuscular:
            limparGrupo ? null : (grupoMuscular ?? this.grupoMuscular),
        diaSemana: limparDia ? null : (diaSemana ?? this.diaSemana),
      );

  @override
  bool operator ==(Object other) =>
      other is TreinoFiltro &&
      other.busca.trim() == busca.trim() &&
      other.grupoMuscular == grupoMuscular &&
      other.diaSemana == diaSemana;

  @override
  int get hashCode => Object.hash(busca.trim(), grupoMuscular, diaSemana);
}
