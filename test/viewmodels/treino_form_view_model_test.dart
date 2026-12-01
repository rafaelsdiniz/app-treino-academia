import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/viewmodels/treino_form_view_model.dart';

import '../fakes.dart';

const _treino = Treino(
  nome: 'Treino A - Peito',
  grupoMuscular: GrupoMuscular.peito,
  diaSemana: 1,
  duracaoMinutos: 60,
);

void main() {
  late TreinoRepositoryFalso repositorio;
  late TreinoFormViewModel vm;

  setUp(() {
    repositorio = TreinoRepositoryFalso();
    vm = TreinoFormViewModel(repositorio);
  });

  group('validarNome', () {
    test('obrigatório', () {
      expect(vm.validarNome(''), isNotNull);
      expect(vm.validarNome('   '), isNotNull);
      expect(vm.validarNome(null), isNotNull);
    });
    test('2 a 80 caracteres, sem contar espaços nas pontas', () {
      expect(vm.validarNome(' A '), isNotNull);
      expect(vm.validarNome('AB'), isNull);
      expect(vm.validarNome('💪'), isNotNull);
      expect(vm.validarNome('💪' * 80), isNull);
      expect(vm.validarNome('A' * 80), isNull);
      expect(vm.validarNome('A' * 81), isNotNull);
    });
  });

  group('validarDuracao', () {
    test('obrigatória e numérica', () {
      expect(vm.validarDuracao(''), isNotNull);
      expect(vm.validarDuracao('abc'), isNotNull);
      expect(vm.validarDuracao('0x10'), isNotNull);
      expect(vm.validarDuracao('45.5'), isNotNull);
    });
    test('entre 5 e 300 minutos', () {
      expect(vm.validarDuracao('4'), isNotNull);
      expect(vm.validarDuracao('5'), isNull);
      expect(vm.validarDuracao('300'), isNull);
      expect(vm.validarDuracao('301'), isNotNull);
    });
  });

  test('validarObservacoes: opcional, até 500 caracteres', () {
    expect(vm.validarObservacoes(null), isNull);
    expect(vm.validarObservacoes(''), isNull);
    expect(vm.validarObservacoes('💪' * 500), isNull);
    expect(vm.validarObservacoes('x' * 500), isNull);
    expect(vm.validarObservacoes('x' * 501), isNotNull);
  });

  test('salvar sem original cria um treino novo', () async {
    expect(vm.editando, isFalse);
    expect(await vm.salvar(_treino), isTrue);
    expect(repositorio.chamadas, ['criar']);
    expect(repositorio.treinos.single.nome, 'Treino A - Peito');
    expect(vm.salvando, isFalse);
  });

  test('salvar com original atualiza mantendo o id', () async {
    const original = Treino(
        id: 7,
        nome: 'Antigo',
        grupoMuscular: GrupoMuscular.costas,
        diaSemana: 2);
    repositorio.treinos.add(original);
    final edicao = TreinoFormViewModel(repositorio, original: original);
    expect(edicao.editando, isTrue);

    expect(await edicao.salvar(_treino), isTrue);
    expect(repositorio.chamadas, ['atualizar 7']);
    expect(repositorio.treinos.single.nome, 'Treino A - Peito');
  });

  test('erro de CHECK do banco vira mensagem amigável', () async {
    repositorio.erro = const PostgrestException(
        message: 'new row violates check constraint', code: '23514');
    expect(await vm.salvar(_treino), isFalse);
    expect(vm.mensagemErro, contains('fora do permitido'));
    expect(vm.salvando, isFalse);
  });

  test('sem internet vira mensagem amigável', () async {
    repositorio.erro = Exception('Failed host lookup');
    expect(await vm.salvar(_treino), isFalse);
    expect(vm.mensagemErro, contains('internet'));
  });
}
