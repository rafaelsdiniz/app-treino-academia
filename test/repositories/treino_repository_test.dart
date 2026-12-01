import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/models/grupo_muscular.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/models/treino_filtro.dart';
import 'package:app_treino_academia/repositories/treino_repository.dart';

/// Testa as consultas montadas pelo TreinoRepository sem internet:
/// um MockClient guarda cada requisição que iria para o Supabase.
void main() {
  late List<http.Request> requisicoes;
  late TreinoRepository repositorio;

  final linha = {
    'id': 1,
    'nome': 'Treino A - Peito',
    'grupo_muscular': 'peito',
    'dia_semana': 1,
    'duracao_minutos': 60,
    'observacoes': null,
    'criado_por_email': 'aluno@unitins.br',
    'created_at': '2026-11-25T10:00:00+00:00',
  };

  setUp(() {
    requisicoes = [];
    final cliente = MockClient((req) async {
      requisicoes.add(req);
      final corpo = switch (req.method) {
        // excluir pede a linha apagada de volta (.select().single()).
        'DELETE' => jsonEncode({'id': 9}),
        'GET' => jsonEncode([linha]),
        _ => jsonEncode(linha),
      };
      return http.Response(corpo, 200,
          request: req,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    repositorio = TreinoRepository(SupabaseClient(
      'http://supabase.teste',
      'chave-falsa',
      httpClient: cliente,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    ));
  });

  Map<String, String> parametros() => requisicoes.single.url.queryParameters;

  group('listar aplica os filtros NA CONSULTA (requisito 7)', () {
    test('sem filtro: só ordena', () async {
      final treinos = await repositorio.listar();
      expect(treinos.single.nome, 'Treino A - Peito');
      expect(requisicoes.single.url.path, '/rest/v1/treinos');
      expect(parametros().containsKey('nome'), isFalse);
      expect(parametros()['order'], contains('dia_semana'));
    });

    test('busca por nome vira ilike na URL', () async {
      await repositorio.listar(filtro: const TreinoFiltro(busca: '  peito '));
      expect(parametros()['nome'], 'ilike.%peito%');
    });

    test('grupo muscular e dia viram eq na URL', () async {
      await repositorio.listar(
        filtro: const TreinoFiltro(
            grupoMuscular: GrupoMuscular.corpoInteiro, diaSemana: 6),
      );
      expect(parametros()['grupo_muscular'], 'eq.corpo_inteiro');
      expect(parametros()['dia_semana'], 'eq.6');
    });
  });

  test('criar faz POST com os campos editáveis', () async {
    final criado = await repositorio.criar(const Treino(
        nome: 'Treino A - Peito',
        grupoMuscular: GrupoMuscular.peito,
        diaSemana: 1));
    final req = requisicoes.single;
    expect(req.method, 'POST');
    expect(jsonDecode(req.body), containsPair('nome', 'Treino A - Peito'));
    expect(criado.id, 1);
  });

  test('atualizar faz PATCH só no id do treino', () async {
    await repositorio.atualizar(const Treino(
        id: 1,
        nome: 'Treino A - Peito',
        grupoMuscular: GrupoMuscular.peito,
        diaSemana: 1));
    expect(requisicoes.single.method, 'PATCH');
    expect(parametros()['id'], 'eq.1');
  });

  test('atualizar sem id não chega a ir para o banco', () async {
    await expectLater(
      repositorio.atualizar(const Treino(
          nome: 'Sem id', grupoMuscular: GrupoMuscular.peito, diaSemana: 1)),
      throwsArgumentError,
    );
    expect(requisicoes, isEmpty);
  });

  test('excluir faz DELETE só no id do treino', () async {
    await repositorio.excluir(9);
    expect(requisicoes.single.method, 'DELETE');
    expect(parametros()['id'], 'eq.9');
  });
}
