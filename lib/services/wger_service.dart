import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Erro de comunicação com a wger, já com mensagem para o usuário.
class WgerException implements Exception {
  const WgerException(this.mensagem);
  final String mensagem;

  @override
  String toString() => 'WgerException: $mensagem';
}

/// SERVICE: único ponto do app que faz HTTP com a API REST pública wger
/// (requisito 3). Não precisa de chave. Documentação: https://wger.de/api/v2/
///
/// Endpoints usados (conferidos com curl em 25/11/2026):
/// - GET /exercisecategory/             -> {count, results: [{id, name}]}
/// - GET /exerciseinfo/?category=ID&limit=N&offset=M
///       -> {count, next, previous, results: [exercício com translations,
///          category, muscles, equipment, images]}
///   Observação: o parâmetro language NÃO filtra exerciseinfo/, por isso o
///   idioma é escolhido no Model (Exercicio.deWger). O antigo
///   /exercise/search/ responde 404.
class WgerService {
  WgerService({http.Client? client, this.tempoLimite = const Duration(seconds: 20)})
      : _client = client ?? http.Client();

  static const urlBase = 'https://wger.de/api/v2';

  final http.Client _client;
  final Duration tempoLimite;

  Future<List<Map<String, dynamic>>> buscarCategorias() async {
    final json = await _get('/exercisecategory/', const {});
    return _resultados(json);
  }

  /// Uma página de exercícios. [categoriaId] null = todas as categorias.
  Future<Map<String, dynamic>> buscarExercicios({
    int? categoriaId,
    int limite = 20,
    int offset = 0,
  }) =>
      _get('/exerciseinfo/', {
        'limit': '$limite',
        'offset': '$offset',
        if (categoriaId != null) 'category': '$categoriaId',
      });

  Future<Map<String, dynamic>> buscarExercicioPorId(int id) =>
      _get('/exerciseinfo/$id/', const {});

  List<Map<String, dynamic>> _resultados(Map<String, dynamic> json) =>
      (json['results'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();

  Future<Map<String, dynamic>> _get(
      String caminho, Map<String, String> parametros) async {
    final uri = Uri.parse('$urlBase$caminho').replace(
      queryParameters: parametros.isEmpty ? null : parametros,
    );
    try {
      final resposta = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(tempoLimite);
      if (resposta.statusCode != 200) {
        throw WgerException(
            'A API wger respondeu com erro ${resposta.statusCode}.');
      }
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (dados is! Map<String, dynamic>) {
        throw const WgerException('Resposta inesperada da API wger.');
      }
      return dados;
    } on WgerException {
      rethrow;
    } on TimeoutException {
      throw const WgerException(
          'A API wger demorou demais para responder. Tente novamente.');
    } on FormatException {
      throw const WgerException('A API wger enviou dados inválidos.');
    } on http.ClientException {
      throw const WgerException(
          'Sem conexão com a API wger. Verifique a internet.');
    }
  }
}
