import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/painel_view_model.dart';

import '../fakes.dart';

/// Quarta-feira, 2 de dezembro de 2026 (weekday 3).
DateTime _quarta() => DateTime(2026, 12, 2, 9);

const _treinos = [
  Treino(id: 1, nome: 'Peito', grupoMuscular: GrupoMuscular.peito,
      diaSemana: 1, duracaoMinutos: 60, quantidadeExercicios: 4),
  Treino(id: 2, nome: 'Pernas', grupoMuscular: GrupoMuscular.pernas,
      diaSemana: 3, duracaoMinutos: 75, quantidadeExercicios: 2),
  Treino(id: 3, nome: 'Costas', grupoMuscular: GrupoMuscular.costas,
      diaSemana: 5, duracaoMinutos: 50, quantidadeExercicios: 3),
  Treino(id: 4, nome: 'Cardio', grupoMuscular: GrupoMuscular.cardio,
      diaSemana: 6, duracaoMinutos: 40),
];

PainelViewModel _vm({
  List<Treino> treinos = _treinos,
  TreinoRepositoryFalso? repositorio,
}) =>
    PainelViewModel(
      repositorio ?? TreinoRepositoryFalso(treinos),
      ExercicioDoTreinoRepositoryFalso(const [
        ExercicioDoTreino(id: 10, treinoId: 2, nome: 'Agachamento', ordem: 0),
        ExercicioDoTreino(id: 11, treinoId: 2, nome: 'Leg press', ordem: 1),
        ExercicioDoTreino(id: 12, treinoId: 1, nome: 'Supino', ordem: 0),
      ]),
      agora: _quarta,
    );

void main() {
  test('carrega o treino de hoje com os exercícios dele', () async {
    final vm = _vm();
    await vm.carregar();

    expect(vm.estado, EstadoTela.sucesso);
    expect(vm.treinoDeHoje?.nome, 'Pernas');
    expect(vm.exerciciosDeHoje.map((e) => e.nome), ['Agachamento', 'Leg press']);
  });

  test('próximos treinos seguem a semana a partir de amanhã', () async {
    final vm = _vm();
    await vm.carregar();

    // Hoje é quarta: sexta, sábado e (dando a volta) segunda.
    expect(vm.proximos.map((t) => t.nome), ['Costas', 'Cardio', 'Peito']);
  });

  test('números da semana somam os treinos', () async {
    final vm = _vm();
    await vm.carregar();

    expect(vm.diasDeTreino, 4);
    expect(vm.totalExercicios, 9);
    expect(vm.minutosNaSemana, 225);
    expect(vm.minutosPorDia, [60, 0, 75, 0, 50, 40, 0]);
  });

  test('sem treino hoje: dia de descanso, sem exercícios', () async {
    final vm = _vm(treinos: _treinos.where((t) => t.diaSemana != 3).toList());
    await vm.carregar();

    expect(vm.treinoDeHoje, isNull);
    expect(vm.exerciciosDeHoje, isEmpty);
  });

  test('plano sugerido cria a semana e sai do estado vazio', () async {
    final repositorio = TreinoRepositoryFalso();
    final vm = _vm(repositorio: repositorio);
    await vm.carregar();
    expect(vm.estado, EstadoTela.vazio);

    await vm.usarPlanoSugerido();

    expect(repositorio.chamadas, contains('plano sugerido'));
    expect(vm.estado, EstadoTela.sucesso);
    expect(vm.diasDeTreino, 5);
    expect(vm.montandoPlano, isFalse);
  });

  test('sem treinos vai para o estado vazio', () async {
    final vm = _vm(treinos: const []);
    await vm.carregar();
    expect(vm.estado, EstadoTela.vazio);
  });

  test('erro do banco vai para o estado de erro', () async {
    final vm =
        _vm(repositorio: TreinoRepositoryFalso()..erro = Exception('falhou'));
    await vm.carregar();

    expect(vm.estado, EstadoTela.erro);
    expect(vm.mensagemErro, isNotNull);
  });
}
