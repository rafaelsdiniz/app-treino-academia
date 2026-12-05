import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';
import 'package:app_treino_academia/viewmodels/catalogo_view_model.dart';
import 'package:app_treino_academia/viewmodels/estado_tela.dart';

import '../fixtures_wger.dart';

http.Response _ok(String corpo) => http.Response(corpo, 200,
    headers: {'content-type': 'application/json; charset=utf-8'});

CatalogoViewModel _vm(Future<http.Response> Function(http.Request) resposta) =>
    CatalogoViewModel(
        ExercicioRepository(WgerService(client: MockClient(resposta))));

void main() {
  test('Troca de categoria refaz a consulta com a categoria escolhida',
      () async {
    final categoriasPedidas = <String?>[];
    final vm = _vm((req) async {
      if (req.url.path.contains('category')) return _ok(categoriasJson);
      categoriasPedidas.add(req.url.queryParameters['category']);
      return _ok(exerciciosJson);
    });
    await vm.carregar();
    await vm.selecionarCategoria(vm.categorias.first);

    expect(categoriasPedidas, [null, '11']);
    expect(vm.categoriaSelecionada?.rotulo, 'Peito');
    expect(vm.estado, EstadoTela.sucesso);
    vm.dispose();
  });

  test('Categoria inicial (treino de peito) já vem filtrada na 1ª consulta',
      () async {
    final categoriasPedidas = <String?>[];
    final vm = CatalogoViewModel(
      ExercicioRepository(WgerService(client: MockClient((req) async {
        if (req.url.path.contains('category')) return _ok(categoriasJson);
        categoriasPedidas.add(req.url.queryParameters['category']);
        return _ok(exerciciosJson);
      }))),
      rotuloInicial: 'Peito',
    );
    await vm.carregar();

    expect(categoriasPedidas, ['11']);
    expect(vm.categoriaSelecionada?.rotulo, 'Peito');

    // Depois, a pessoa pode voltar para "Todos" normalmente.
    await vm.selecionarCategoria(null);
    expect(categoriasPedidas, ['11', null]);
    vm.dispose();
  });

  test('Busca filtra localmente e sem resultado vira estado vazio', () async {
    var chamadas = 0;
    final vm = _vm((req) async {
      if (req.url.path.contains('category')) return _ok(categoriasJson);
      chamadas++;
      return _ok(exerciciosJson);
    });
    await vm.carregar();

    vm.buscar('supino');
    expect(vm.exerciciosVisiveis.map((e) => e.nome), ['Supino reto']);
    expect(vm.estado, EstadoTela.sucesso);

    vm.buscar('xyz');
    expect(vm.exerciciosVisiveis, isEmpty);
    expect(vm.estado, EstadoTela.vazio);

    vm.limparBusca();
    expect(vm.estado, EstadoTela.sucesso);
    expect(chamadas, 1); // buscar não chama a API
    vm.dispose();
  });

  test('Erro da API vira estado de erro com mensagem', () async {
    final vm = _vm((_) async => http.Response('erro', 503));
    await vm.carregar();
    expect(vm.estado, EstadoTela.erro);
    expect(vm.mensagemErro, contains('503'));
    vm.dispose();
  });

  test('Carregar mais junta a próxima página usando o offset certo',
      () async {
    final offsets = <String?>[];
    final vm = _vm((req) async {
      if (req.url.path.contains('category')) return _ok(categoriasJson);
      final offset = req.url.queryParameters['offset'];
      offsets.add(offset);
      return _ok(offset == '0' ? paginaUmJson : paginaDoisJson);
    });
    await vm.carregar();
    expect(vm.temMais, isTrue);
    expect(vm.exercicios.map((e) => e.nome), ['Supino reto']);

    await vm.carregarMais();
    expect(offsets, ['0', '2']); // avança pelo que a API devolveu (2)
    expect(vm.exercicios.map((e) => e.nome), ['Supino reto', 'Crucifixo']);
    expect(vm.temMais, isFalse);
    vm.dispose();
  });

  test('Falha ao carregar mais mantém a lista e permite tentar de novo',
      () async {
    var falhar = false;
    final vm = _vm((req) async {
      if (req.url.path.contains('category')) return _ok(categoriasJson);
      if (req.url.queryParameters['offset'] == '0') return _ok(paginaUmJson);
      return falhar ? http.Response('x', 500) : _ok(paginaDoisJson);
    });
    await vm.carregar();

    falhar = true;
    await vm.carregarMais();
    expect(vm.estado, EstadoTela.sucesso);
    expect(vm.exercicios, hasLength(1));
    expect(vm.erroCarregarMais, isNotNull);

    falhar = false;
    await vm.carregarMais();
    expect(vm.exercicios, hasLength(2));
    expect(vm.erroCarregarMais, isNull);
    vm.dispose();
  });
}
