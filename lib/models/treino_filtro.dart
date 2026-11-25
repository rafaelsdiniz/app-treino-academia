import 'package:app_treino_academia/models/grupo_muscular.dart';

/// MODEL: filtros aplicados na CONSULTA ao Supabase (requisito 7).
/// Campo null/vazio = filtro desligado.
///
/// TODO(João Vitor Araújo): adicionar copyWith (com forma de limpar um campo),
/// e um getter `quantidadeAtivos` para mostrar no ícone de filtro.
class TreinoFiltro {
  const TreinoFiltro({this.busca = '', this.grupoMuscular, this.diaSemana});

  /// Texto buscado no nome do treino (ilike).
  final String busca;
  final GrupoMuscular? grupoMuscular;

  /// 1 = segunda ... 7 = domingo.
  final int? diaSemana;

  bool get vazio =>
      busca.trim().isEmpty && grupoMuscular == null && diaSemana == null;
}
