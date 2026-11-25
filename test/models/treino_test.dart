import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';

void main() {
  test('Treino.fromMap lê uma linha do Supabase', () {
    final treino = Treino.fromMap({
      'id': 3,
      'nome': 'Treino C - Pernas',
      'grupo_muscular': 'pernas',
      'dia_semana': 3,
      'duracao_minutos': 75,
      'observacoes': null,
      'criado_por_email': 'aluno@unitins.br',
      'created_at': '2026-11-25T10:00:00+00:00',
    });
    expect(treino.id, 3);
    expect(treino.grupoMuscular, GrupoMuscular.pernas);
    expect(treino.diaSemana, 3);
    expect(treino.criadoEm, isNotNull);
  });

  test('Treino.toMap envia só os campos editáveis, sem espaços sobrando', () {
    const treino = Treino(
      id: 9,
      nome: '  Full body  ',
      grupoMuscular: GrupoMuscular.corpoInteiro,
      diaSemana: 7,
      observacoes: '   ',
    );
    expect(treino.toMap(), {
      'nome': 'Full body',
      'grupo_muscular': 'corpo_inteiro',
      'dia_semana': 7,
      'duracao_minutos': 60,
      'observacoes': null,
    });
  });

  test('GrupoMuscular.deValor rejeita valor fora do CHECK do banco', () {
    expect(() => GrupoMuscular.deValor('peitoral'), throwsArgumentError);
  });
}
