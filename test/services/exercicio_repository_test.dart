import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/repositories/exercicio_repository.dart';
import 'package:app_treino_academia/services/wger_service.dart';

import '../fixtures_wger.dart';

void main() {
  test('Monta a URL certa e prefere o nome em português', () async {
    late Uri chamada;
    final cliente = MockClient((req) async {
      chamada = req.url;
      return http.Response(exerciciosJson, 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final repo = ExercicioRepository(WgerService(client: cliente));

    final lista = await repo.listarExercicios(categoriaId: 11);

    expect(chamada.path, '/api/v2/exerciseinfo/');
    expect(chamada.queryParameters['category'], '11');
    expect(chamada.queryParameters['limit'], '20');
    // O terceiro item não tem tradução nenhuma e é descartado.
    final itens = lista.itens;
    expect(itens.map((e) => e.nome), ['Supino reto', 'Seated Hip Adduction']);
    expect(itens.first.descricao, 'Deite no banco e empurre .');
    expect(itens.first.musculos, ['Peito']);
    expect(itens.first.imagemUrl, endsWith('Bench-press-1.png'));
    expect(lista.temMais, isFalse);
  });

  test('Status diferente de 200 vira WgerException', () async {
    final cliente = MockClient((_) async => http.Response('{}', 500));
    final repo = ExercicioRepository(WgerService(client: cliente));
    expect(repo.listarExercicios(), throwsA(isA<WgerException>()));
  });

  test('Falha de rede vira WgerException com mensagem amigável', () async {
    final cliente =
        MockClient((_) async => throw http.ClientException('sem rede'));
    final repo = ExercicioRepository(WgerService(client: cliente));
    expect(
      repo.listarCategorias(),
      throwsA(isA<WgerException>().having(
          (e) => e.mensagem, 'mensagem', contains('Sem conexão'))),
    );
  });

  test('Categorias são traduzidas e ordenadas', () async {
    final cliente =
        MockClient((_) async => http.Response(categoriasJson, 200));
    final repo = ExercicioRepository(WgerService(client: cliente));
    final categorias = await repo.listarCategorias();
    expect(categorias.map((c) => c.rotulo), ['Peito', 'Pernas']);
  });

  test('Página informa se há mais e quantos itens a API devolveu', () async {
    final cliente = MockClient((_) async => http.Response(paginaUmJson, 200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    final repo = ExercicioRepository(WgerService(client: cliente));
    final pagina = await repo.listarExercicios(limite: 2);
    expect(pagina.temMais, isTrue);
    expect(pagina.total, 3);
    expect(pagina.itens, hasLength(1)); // o item sem tradução saiu
    expect(pagina.recebidos, 2); // mas o offset avança 2
  });

  test('buscarPorId usa exerciseinfo/ID/', () async {
    late Uri chamada;
    final cliente = MockClient((req) async {
      chamada = req.url;
      return http.Response(
          '{"id":3,"category":{"id":11,"name":"Chest"},"muscles":[],'
          '"equipment":[],"images":[],"translations":'
          '[{"id":3,"name":"Crucifixo","language":7,"description":""}]}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final repo = ExercicioRepository(WgerService(client: cliente));
    final exercicio = await repo.buscarPorId(3);
    expect(chamada.path, '/api/v2/exerciseinfo/3/');
    expect(exercicio?.nome, 'Crucifixo');
  });

  test('Músculos são traduzidos e os desconhecidos ficam como vieram', () {
    expect(Exercicio.traduzirMusculo('Biceps'), 'Bíceps');
    expect(Exercicio.traduzirMusculo('Algo novo'), 'Algo novo');
  });
}
