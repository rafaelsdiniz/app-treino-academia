import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/models/treino.dart';

void main() {
  test('Perfil lê e grava a linha de public.perfis', () {
    final perfil = Perfil.fromMap({
      'id': 'u1',
      'nome': 'Rafael',
      'objetivo': 'hipertrofia',
      'nivel': 'intermediario',
      'peso_kg': 78.5,
      'altura_cm': 180,
      'data_nascimento': '2003-04-09',
    });
    expect(perfil.objetivo, Objetivo.hipertrofia);
    expect(perfil.nivel, NivelTreino.intermediario);
    expect(perfil.toMap()['data_nascimento'], '2003-04-09');
    expect(perfil.toMap()['objetivo'], 'hipertrofia');
  });

  test('idade conta só aniversários já feitos e IMC usa peso/altura²', () {
    final perfil = Perfil(
      id: 'u1',
      nome: 'R',
      pesoKg: 81,
      alturaCm: 180,
      dataNascimento: DateTime(2000, 12, 10),
    );
    expect(perfil.idadeEm(DateTime(2026, 12, 9)), 25);
    expect(perfil.idadeEm(DateTime(2026, 12, 10)), 26);
    expect(perfil.imc, closeTo(25.0, 0.01));
    expect(const Perfil(id: 'u1', nome: 'R').imc, isNull);
  });

  test('ExercicioDoTreino: resumo com e sem carga', () {
    const sem = ExercicioDoTreino(treinoId: 1, nome: 'Barra', series: 3, repeticoes: 8);
    const com = ExercicioDoTreino(
        treinoId: 1, nome: 'Rosca', series: 4, repeticoes: 12, cargaKg: 12.5);
    expect(sem.resumo, '3 × 8');
    expect(com.resumo, '4 × 12 • 12,5 kg');
    expect(com.toMap().containsKey('id'), isFalse);
  });

  test('Treino lê a contagem de exercícios que vem junto da consulta', () {
    final treino = Treino.fromMap({
      'id': 1,
      'nome': 'A',
      'grupo_muscular': 'peito',
      'dia_semana': 1,
      'exercicios_do_treino': [
        {'count': 5},
      ],
    });
    expect(treino.quantidadeExercicios, 5);
  });
}
