import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';
import 'package:app_treino_academia/viewmodels/treinos_view_model.dart';

import '../fakes.dart';

const _a = Treino(
    id: 1, nome: 'Treino A', grupoMuscular: GrupoMuscular.peito, diaSemana: 1);
const _b = Treino(
    id: 2, nome: 'Treino B', grupoMuscular: GrupoMuscular.costas, diaSemana: 2);

/// Repository que só responde quando o teste mandar.
class _RepositorioLento extends TreinoRepositoryFalso {
  final respostas = <Completer<List<Treino>>>[];

  @override
  Future<List<Treino>> listar(
      {TreinoFiltro filtro = const TreinoFiltro()}) {
    final resposta = Completer<List<Treino>>();
    respostas.add(resposta);
    return resposta.future;
  }
}

void main() {
  test('resposta de consulta antiga não sobrescreve o filtro novo', () async {
    final repositorio = _RepositorioLento();
    final vm = TreinosViewModel(repositorio);
    final antiga = vm.carregar();
    final nova = vm.aplicarFiltro(
        const TreinoFiltro(grupoMuscular: GrupoMuscular.costas));

    repositorio.respostas[1].complete([_b]);
    await nova;
    repositorio.respostas[0].complete([_a, _b]); // chega atrasada
    await antiga;

    expect(vm.treinos.map((t) => t.id), [2]);
    expect(vm.estado, EstadoTela.sucesso);
  });

  test('carregar: sucesso com itens e vazio sem itens', () async {
    final vm = TreinosViewModel(TreinoRepositoryFalso([_a, _b]));
    await vm.carregar();
    expect(vm.estado, EstadoTela.sucesso);
    expect(vm.treinos, hasLength(2));

    final vazio = TreinosViewModel(TreinoRepositoryFalso());
    await vazio.carregar();
    expect(vazio.estado, EstadoTela.vazio);
  });

  test('carregar: erro do banco vai para o estado de erro', () async {
    final repositorio = TreinoRepositoryFalso()
      ..erro = const PostgrestException(
          message: 'permission denied', code: '42501');
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();
    expect(vm.estado, EstadoTela.erro);
    expect(vm.mensagemErro, contains('sessão'));
  });

  test('excluir tira o item da lista e avisa', () async {
    final repositorio = TreinoRepositoryFalso([_a, _b]);
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();

    await vm.excluir(_a);
    expect(repositorio.chamadas.last, 'excluir 1');
    expect(vm.treinos.map((t) => t.id), [2]);
    expect(vm.consumirMensagem(), contains('excluído'));
    expect(vm.consumirMensagem(), isNull, reason: 'a mensagem é consumida');
  });

  test('excluir o último item mostra o estado vazio', () async {
    final vm = TreinosViewModel(TreinoRepositoryFalso([_a]));
    await vm.carregar();
    await vm.excluir(_a);
    expect(vm.estado, EstadoTela.vazio);
  });

  test('excluir com erro mantém o item e mostra o motivo', () async {
    final repositorio = TreinoRepositoryFalso([_a]);
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();
    repositorio.erro = Exception('sem rede');

    await vm.excluir(_a);
    expect(vm.treinos, hasLength(1));
    expect(vm.consumirMensagem(), contains('Não foi possível excluir'));
    expect(vm.excluindo, isEmpty);
  });

  test('duplo toque em excluir chama o banco uma vez só', () async {
    final repositorio = TreinoRepositoryFalso([_a]);
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();
    await Future.wait([vm.excluir(_a), vm.excluir(_a)]);
    expect(repositorio.chamadas.where((c) => c.startsWith('excluir')),
        hasLength(1));
  });

  test('aplicarFiltro consulta de novo e limparFiltros volta tudo', () async {
    final repositorio = TreinoRepositoryFalso([_a, _b]);
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();

    await vm.aplicarFiltro(
        const TreinoFiltro(grupoMuscular: GrupoMuscular.costas));
    expect(repositorio.ultimoFiltro?.grupoMuscular, GrupoMuscular.costas);
    expect(vm.treinos.map((t) => t.id), [2]);

    await vm.aplicarFiltro(const TreinoFiltro(diaSemana: 7));
    expect(vm.estado, EstadoTela.vazio);

    await vm.limparFiltros();
    expect(vm.filtro.vazio, isTrue);
    expect(vm.treinos, hasLength(2));
  });

  test('buscar espera 400 ms e consulta uma vez só', () async {
    final repositorio = TreinoRepositoryFalso([_a, _b]);
    final vm = TreinosViewModel(repositorio);
    await vm.carregar();
    repositorio.chamadas.clear();

    vm
      ..buscar('T')
      ..buscar('Tr')
      ..buscar('Treino B');
    expect(repositorio.chamadas, isEmpty, reason: 'ainda dentro da espera');

    await Future<void>.delayed(
        TreinosViewModel.esperaBusca + const Duration(milliseconds: 100));
    expect(repositorio.chamadas, ['listar']);
    expect(vm.filtro.busca, 'Treino B');
    expect(vm.treinos.map((t) => t.id), [2]);
    vm.dispose();
  });
}
