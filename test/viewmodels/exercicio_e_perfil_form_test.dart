import 'package:flutter_test/flutter_test.dart';

import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/viewmodels/exercicio_do_treino_form_view_model.dart';
import 'package:app_treino_academia/viewmodels/perfil_form_view_model.dart';

import '../fakes.dart';

void main() {
  group('formulário de exercício', () {
    final vm = ExercicioDoTreinoFormViewModel(
      ExercicioDoTreinoRepositoryFalso(),
      inicial: const ExercicioDoTreino(treinoId: 1, nome: ''),
    );

    test('valida séries, repetições e carga como o banco', () {
      expect(vm.validarNome(' '), isNotNull);
      expect(vm.validarNome('Supino'), isNull);
      expect(vm.validarSeries('0'), isNotNull);
      expect(vm.validarSeries('21'), isNotNull);
      expect(vm.validarSeries('4'), isNull);
      expect(vm.validarRepeticoes(''), isNotNull);
      expect(vm.validarRepeticoes('100'), isNull);
      expect(vm.validarCarga(''), isNull);
      expect(vm.validarCarga('12,5'), isNull);
      expect(vm.validarCarga('abc'), isNotNull);
      expect(ExercicioDoTreinoFormViewModel.lerCarga('12,5'), 12.5);
    });

    test('novo exercício é criado; existente é atualizado', () async {
      final repo = ExercicioDoTreinoRepositoryFalso(const [
        ExercicioDoTreino(id: 9, treinoId: 1, nome: 'Remada'),
      ]);
      final novo = ExercicioDoTreinoFormViewModel(repo,
          inicial: const ExercicioDoTreino(treinoId: 1, nome: ''));
      expect(await novo.salvar(
              const ExercicioDoTreino(treinoId: 1, nome: 'Supino')),
          isTrue);

      final edicao = ExercicioDoTreinoFormViewModel(repo,
          inicial: const ExercicioDoTreino(id: 9, treinoId: 1, nome: 'Remada'));
      expect(await edicao.salvar(
              const ExercicioDoTreino(treinoId: 1, nome: 'Remada baixa')),
          isTrue);

      expect(repo.chamadas, ['criar', 'atualizar 9']);
      expect(repo.exercicios.map((e) => e.nome), ['Remada baixa', 'Supino']);
    });

    test('erro do banco vira mensagem e não fecha a tela', () async {
      final repo = ExercicioDoTreinoRepositoryFalso()..erro = Exception('x');
      final vm = ExercicioDoTreinoFormViewModel(repo,
          inicial: const ExercicioDoTreino(treinoId: 1, nome: ''));
      expect(
          await vm.salvar(const ExercicioDoTreino(treinoId: 1, nome: 'Supino')),
          isFalse);
      expect(vm.mensagemErro, isNotNull);
    });
  });

  group('formulário de perfil', () {
    final vm = PerfilFormViewModel(PerfilRepositoryFalso());

    test('peso e altura são opcionais, mas dentro da faixa', () {
      expect(vm.validarNome('R'), isNotNull);
      expect(vm.validarNome('Rafael'), isNull);
      expect(vm.validarPeso(''), isNull);
      expect(vm.validarPeso('72,5'), isNull);
      expect(vm.validarPeso('10'), isNotNull);
      expect(vm.validarAltura(''), isNull);
      expect(vm.validarAltura('175'), isNull);
      expect(vm.validarAltura('300'), isNotNull);
    });

    test('salvar grava o perfil', () async {
      final repo = PerfilRepositoryFalso();
      final ok = await PerfilFormViewModel(repo).salvar(
          const Perfil(id: 'u1', nome: 'Rafael', objetivo: Objetivo.forca));
      expect(ok, isTrue);
      expect(repo.perfis['u1']?.objetivo, Objetivo.forca);
    });
  });
}
