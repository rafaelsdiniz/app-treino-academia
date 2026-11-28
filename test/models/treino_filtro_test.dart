import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';

void main() {
  test('quantidadeAtivos conta só os filtros ligados', () {
    expect(const TreinoFiltro().quantidadeAtivos, 0);
    expect(const TreinoFiltro(busca: '   ').quantidadeAtivos, 0);
    expect(
      const TreinoFiltro(
              busca: 'a', grupoMuscular: GrupoMuscular.peito, diaSemana: 1)
          .quantidadeAtivos,
      3,
    );
  });

  test('copyWith troca só o que foi passado e limpa quando pedido', () {
    const filtro = TreinoFiltro(
        busca: 'treino', grupoMuscular: GrupoMuscular.peito, diaSemana: 2);

    final semGrupo = filtro.copyWith(limparGrupo: true);
    expect(semGrupo.grupoMuscular, isNull);
    expect(semGrupo.busca, 'treino');
    expect(semGrupo.diaSemana, 2);

    final outroDia = filtro.copyWith(diaSemana: 5);
    expect(outroDia.diaSemana, 5);
    expect(outroDia.grupoMuscular, GrupoMuscular.peito);

    expect(filtro.copyWith(limparDia: true).diaSemana, isNull);
  });

  test('filtros iguais são ==, ignorando espaços na busca', () {
    expect(const TreinoFiltro(busca: 'a '), const TreinoFiltro(busca: 'a'));
    expect(const TreinoFiltro(diaSemana: 1),
        isNot(const TreinoFiltro(diaSemana: 2)));
  });
}
