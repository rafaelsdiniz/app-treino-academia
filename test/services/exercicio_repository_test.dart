import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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
    expect(lista.map((e) => e.nome), ['Supino reto', 'Seated Hip Adduction']);
    expect(lista.first.descricao, 'Deite no banco e empurre .');
    expect(lista.first.musculos, ['Chest']);
    expect(lista.first.imagemUrl, endsWith('Bench-press-1.png'));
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
}
